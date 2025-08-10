const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const db = new sqlite3.Database('./database.db');
const app = express();
const PORT = 3000;

app.use(express.json());

// Middleware para logs
app.use((req, res, next) => {
    console.log(`${new Date().toISOString()} - ${req.method} ${req.url}`);
    next();
});

// Rotas de Produtos
app.get('/produtos', (req, res) => {
    const { categoria, estoque_minimo } = req.query;
    let sql = 'SELECT * FROM produtos';
    const params = [];

    if (categoria) {
        sql += ' WHERE categoria = ?';
        params.push(categoria);
    }

    if (estoque_minimo === 'true') {
        sql += (params.length ? ' AND' : ' WHERE') + ' estoque <= 5';
    }

    db.all(sql, params, (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(rows);
    });
});

app.post('/produtos', (req, res) => {
    const { codigo, nome, descricao, preco, estoque, categoria } = req.body;
    
    db.run(
        `INSERT INTO produtos (codigo, nome, descricao, preco, estoque, categoria) 
         VALUES (?, ?, ?, ?, ?, ?)`,
        [codigo, nome, descricao, preco, estoque, categoria],
        function(err) {
            if (err) return res.status(400).json({ error: err.message });
            res.status(201).json({ id: this.lastID });
        }
    );
});

// Rotas de Vendas
app.post('/vendas', (req, res) => {
    const { itens, forma_pagamento } = req.body;
    const total = itens.reduce((acc, item) => acc + (item.preco * item.quantidade), 0);

    db.serialize(() => {
        db.run('BEGIN TRANSACTION');

        db.run(
            'INSERT INTO vendas (total, forma_pagamento) VALUES (?, ?)',
            [total, forma_pagamento],
            function(err) {
                if (err) return rollback(res, err);

                const vendaId = this.lastID;
                let error = null;

                itens.forEach(item => {
                    db.run(
                        `INSERT INTO itens_venda 
                         (venda_id, produto_id, quantidade, preco_unitario) 
                         VALUES (?, ?, ?, ?)`,
                        [vendaId, item.id, item.quantidade, item.preco],
                        (err) => error = error || err
                    );

                    db.run(
                        'UPDATE produtos SET estoque = estoque - ? WHERE id = ?',
                        [item.quantidade, item.id],
                        (err) => error = error || err
                    );
                });

                if (error) return rollback(res, error);
                
                db.run('COMMIT');
                res.status(201).json({ id: vendaId, total });
            }
        );
    });
});

function rollback(res, err) {
    db.run('ROLLBACK');
    res.status(500).json({ error: err.message });
}

app.listen(PORT, () => {
    console.log(`Servidor rodando na porta ${PORT}`);
    initializeDatabase();
});

function initializeDatabase() {
    db.run(`CREATE TABLE IF NOT EXISTS produtos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        codigo TEXT UNIQUE,
        nome TEXT NOT NULL,
        descricao TEXT,
        preco REAL NOT NULL CHECK(preco > 0),
        estoque INTEGER NOT NULL DEFAULT 0 CHECK(estoque >= 0),
        categoria TEXT,
        data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )`);

    // Criar outras tabelas conforme necessário
}