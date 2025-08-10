const api = 'api.php';
const form = document.getElementById('product-form');
const tableBody = document.querySelector('#products-table tbody');
const saveBtn = document.getElementById('save-btn');
const cancelBtn = document.getElementById('cancel-btn');

function qs(id){return document.getElementById(id);}

async function callApi(payload, method='POST'){
  const res = await fetch(api, {
    method,
    headers: {'Content-Type':'application/json'},
    body: JSON.stringify(payload)
  });
  return res.json();
}

async function loadProducts(){
  const res = await fetch(api+'?action=list');
  const data = await res.json();
  if(!data.success) return alert('Erro ao carregar produtos');
  tableBody.innerHTML = '';
  data.data.forEach(p => {
    const tr = document.createElement('tr');
    tr.innerHTML = `
      <td>${p.id}</td>
      <td>${escapeHtml(p.name)}</td>
      <td>${escapeHtml(p.sku ?? '')}</td>
      <td>R$ ${Number(p.price).toFixed(2)}</td>
      <td>${p.quantity}</td>
      <td class="actions">
        <button class="btn-edit" data-id="${p.id}">Editar</button>
        <button class="btn-del" data-id="${p.id}">Excluir</button>
      </td>
    `;
    tableBody.appendChild(tr);
  });
}

function escapeHtml(s){ return String(s).replace(/[&<>"']/g, m => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m])); }

tableBody.addEventListener('click', async (e) => {
  const id = e.target.dataset.id;
  if(!id) return;
  if(e.target.classList.contains('btn-edit')){
    const tr = e.target.closest('tr');
    qs('product-id').value = id;
    qs('name').value = tr.children[1].textContent;
    qs('sku').value = tr.children[2].textContent;
    qs('price').value = tr.children[3].textContent.replace('R$','').trim();
    qs('quantity').value = tr.children[4].textContent;
    window.scrollTo({top:0,behavior:'smooth'});
  }
  if(e.target.classList.contains('btn-del')){
    if(!confirm('Excluir este produto?')) return;
    const res = await callApi({ action:'delete', id: id });
    if(res.success) loadProducts();
    else alert(res.error || 'Erro ao excluir');
  }
});

form.addEventListener('submit', async (ev) => {
  ev.preventDefault();
  saveBtn.disabled = true;
  const payload = {
    action: qs('product-id').value ? 'update' : 'create',
    id: qs('product-id').value,
    name: qs('name').value.trim(),
    sku: qs('sku').value.trim(),
    price: parseFloat(qs('price').value) || 0,
    quantity: parseInt(qs('quantity').value) || 0
  };
  const res = await callApi(payload);
  saveBtn.disabled = false;
  if(res.success){
    resetForm();
    loadProducts();
  } else {
    alert(res.error || 'Erro');
  }
});

cancelBtn.addEventListener('click', (e) => {
  e.preventDefault();
  resetForm();
});

function resetForm(){
  qs('product-id').value = '';
  qs('name').value = '';
  qs('sku').value = '';
  qs('price').value = '0.00';
  qs('quantity').value = '0';
}

window.addEventListener('load', loadProducts);
