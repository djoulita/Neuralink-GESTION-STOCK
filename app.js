// Main JavaScript file for Neural Ink Gestion application
// Initializes the application, sets up event listeners, and manages overall application state

import { initEmployees } from './modules/employees.js';
import { initStock } from './modules/stock.js';
import { initClients } from './modules/clients.js';
import { initOrders } from './modules/orders.js';

// Data storage
const appData = {
    employees: [
        { 
            id: 'NL-2025-001', 
            nom: 'Dupont', 
            prenom: 'Jean', 
            poste: 'Directeur', 
            email: 'jean.dupont@neuralink.com',
            phone: '+33 6 12 34 56 78',
            address: '123 Rue de la Tech, 75000 Paris'
        },
        { 
            id: 'NL-2025-002', 
            nom: 'Martin', 
            prenom: 'Marie', 
            poste: 'Développeur', 
            email: 'marie.martin@neuralink.com',
            phone: '+33 6 98 76 54 32',
            address: '456 Avenue Innovation, 75001 Paris'
        },
        { 
            id: 'NL-2025-003', 
            nom: 'Bernard', 
            prenom: 'Pierre', 
            poste: 'Gestionnaire Stock', 
            email: 'pierre.bernard@neuralink.com',
            phone: '+33 6 11 22 33 44',
            address: '789 Boulevard Futur, 75002 Paris'
        },
    ],
    stock: [
        { id: 1, name: 'Processeur AI', price: 599.99, quantity: 15, icon: '⚙️' },
        { id: 2, name: 'Câble Optique', price: 29.99, quantity: 50, icon: '📡' },
        { id: 3, name: 'Module Mémoire', price: 149.99, quantity: 30, icon: '💾' },
        { id: 4, name: 'Dissipateur Thermique', price: 79.99, quantity: 25, icon: '❄️' },
    ],
    clients: [
        { clientId: 1, nom: 'Dupont', prenom: 'Jean', orderId: 'CMD001', article: 'Processeur AI', qty: 2, total: 1199.98 },
        { clientId: 2, nom: 'Martin', prenom: 'Sophie', orderId: 'CMD002', article: 'Câble Optique', qty: 10, total: 299.90 },
        { clientId: 3, nom: 'Leclerc', prenom: 'Paul', orderId: 'CMD003', article: 'Module Mémoire', qty: 5, total: 749.95 },
    ],
    orders: [
        { orderId: 'CMD001', client: 'Dupont Jean', date: '2025-11-10', status: 'Livrée', total: 1199.98 },
        { orderId: 'CMD002', client: 'Martin Sophie', date: '2025-11-11', status: 'En cours', total: 299.90 },
        { orderId: 'CMD003', client: 'Leclerc Paul', date: '2025-11-12', status: 'En attente', total: 749.95 },
    ]
};

// Initialize app on DOM load
document.addEventListener('DOMContentLoaded', () => {
    initializeApp();
});

function initializeApp() {
    setupNavigation();
    loadAllData();
    setupEventListeners();
    setupModalListeners();
}

// Navigation setup
function setupNavigation() {
    const navLinks = document.querySelectorAll('.nav-link');
    const sections = document.querySelectorAll('.section');

    navLinks.forEach(link => {
        link.addEventListener('click', (e) => {
            e.preventDefault();
            
            const targetSection = link.dataset.section;
            
            navLinks.forEach(l => l.classList.remove('active'));
            sections.forEach(s => s.classList.remove('active'));
            
            link.classList.add('active');
            document.getElementById(targetSection).classList.add('active');
        });
    });
}

// Setup event listeners
function setupEventListeners() {
    document.getElementById('btn-add-employee')?.addEventListener('click', openEmployeeModal);
    document.getElementById('btn-add-stock')?.addEventListener('click', () => alert('✅ Ajouter un produit'));
    document.getElementById('btn-add-client')?.addEventListener('click', () => alert('✅ Ajouter un client'));
    document.getElementById('btn-add-order')?.addEventListener('click', () => alert('✅ Ajouter une commande'));
    document.getElementById('btn-new-order')?.addEventListener('click', () => alert('✅ Nouvelle commande'));
    
    // Search listeners
    document.getElementById('search-employees')?.addEventListener('input', (e) => filterTable('employees', e.target.value));
    document.getElementById('search-stock')?.addEventListener('input', (e) => filterGrid('stock', e.target.value));
    document.getElementById('search-clients')?.addEventListener('input', (e) => filterTable('clients', e.target.value));
    document.getElementById('search-orders')?.addEventListener('input', (e) => filterTable('orders', e.target.value));
}

// Modal listeners
function setupModalListeners() {
    const modal = document.getElementById('modal-employee');
    const form = document.getElementById('employee-form');
    const closeBtn = document.getElementById('modal-close');
    const cancelBtn = document.getElementById('modal-cancel');

    closeBtn?.addEventListener('click', closeEmployeeModal);
    cancelBtn?.addEventListener('click', closeEmployeeModal);
    form?.addEventListener('submit', handleAddEmployee);

    // Close modal on background click
    modal?.addEventListener('click', (e) => {
        if (e.target === modal) closeEmployeeModal();
    });
}

// Open Employee Modal
function openEmployeeModal() {
    const modal = document.getElementById('modal-employee');
    modal.classList.add('active');
    document.getElementById('employee-form').reset();
}

// Close Employee Modal
function closeEmployeeModal() {
    const modal = document.getElementById('modal-employee');
    modal.classList.remove('active');
}

// Handle Add Employee
function handleAddEmployee(e) {
    e.preventDefault();
    
    const formData = new FormData(document.getElementById('employee-form'));
    const newEmployee = {
        id: formData.get('id'),
        nom: formData.get('nom'),
        prenom: formData.get('prenom'),
        poste: formData.get('poste'),
        email: formData.get('email'),
        phone: formData.get('phone'),
        address: formData.get('address')
    };

    appData.employees.push(newEmployee);
    loadEmployeesData();
    closeEmployeeModal();
    
    // Notification
    showNotification(`✅ Employé ${newEmployee.prenom} ${newEmployee.nom} ajouté avec succès !`);
}

// Show notification
function showNotification(message) {
    const notif = document.createElement('div');
    notif.className = 'notification';
    notif.textContent = message;
    document.body.appendChild(notif);
    
    setTimeout(() => {
        notif.classList.add('show');
    }, 10);
    
    setTimeout(() => {
        notif.classList.remove('show');
        setTimeout(() => notif.remove(), 300);
    }, 3000);
}

// Load all data
function loadAllData() {
    loadEmployeesData();
    loadStockData();
    loadClientsData();
    loadOrdersData();
}

// Load Employees
function loadEmployeesData() {
    const tbody = document.getElementById('employees-table-body');
    if (!tbody) return;
    
    tbody.innerHTML = appData.employees.map(emp => `
        <tr>
            <td><span class="id-badge">${emp.id}</span></td>
            <td>${emp.nom}</td>
            <td>${emp.prenom}</td>
            <td><span class="poste-badge">${emp.poste}</span></td>
            <td><a href="mailto:${emp.email}" class="email-link">${emp.email}</a></td>
            <td><a href="tel:${emp.phone}" class="phone-link">${emp.phone}</a></td>
            <td>${emp.address}</td>
            <td>
                <button class="action-btn edit" onclick="editEmployee('${emp.id}')">✎</button>
                <button class="action-btn delete" onclick="deleteEmployee('${emp.id}')">✕</button>
            </td>
        </tr>
    `).join('');
}

// Load Stock
function loadStockData() {
    const grid = document.getElementById('stock-grid');
    if (!grid) return;
    
    grid.innerHTML = appData.stock.map(product => `
        <div class="product-card" data-product-id="${product.id}">
            <div class="product-image">${product.icon}</div>
            <div class="product-content">
                <div class="product-name">${product.name}</div>
                <div class="product-info">
                    <p><strong>Prix:</strong> ${product.price.toFixed(2)}€</p>
                    <p><strong>Stock:</strong> ${product.quantity} unités</p>
                </div>
                <div class="product-actions">
                    <button onclick="editStock(${product.id})">Modifier</button>
                    <button onclick="deleteStock(${product.id})">Supprimer</button>
                </div>
            </div>
        </div>
    `).join('');
}

// Load Clients
function loadClientsData() {
    const tbody = document.getElementById('clients-table-body');
    if (!tbody) return;
    
    tbody.innerHTML = appData.clients.map(client => `
        <tr>
            <td>#${client.clientId}</td>
            <td>${client.nom}</td>
            <td>${client.prenom}</td>
            <td>${client.orderId}</td>
            <td>${client.article}</td>
            <td>${client.qty}</td>
            <td>${client.total.toFixed(2)}€</td>
            <td>
                <button class="action-btn edit" onclick="editClient(${client.clientId})">✎</button>
                <button class="action-btn delete" onclick="deleteClient(${client.clientId})">✕</button>
            </td>
        </tr>
    `).join('');
}

// Load Orders
function loadOrdersData() {
    const tbody = document.getElementById('orders-table-body');
    if (!tbody) return;
    
    tbody.innerHTML = appData.orders.map(order => {
        const statusClass = order.status === 'Livrée' ? 'livrée' : order.status.includes('attente') ? 'attente' : 'en';
        return `
        <tr>
            <td>${order.orderId}</td>
            <td>${order.client}</td>
            <td>${order.date}</td>
            <td><span class="status ${statusClass}">${order.status}</span></td>
            <td>${order.total.toFixed(2)}€</td>
            <td>
                <button class="action-btn edit" onclick="editOrder('${order.orderId}')">✎</button>
                <button class="action-btn delete" onclick="deleteOrder('${order.orderId}')">✕</button>
            </td>
        </tr>
    `}).join('');
}

// Filter functions
function filterTable(type, searchValue) {
    const rows = document.querySelectorAll(`#${type}-table-body tr`);
    rows.forEach(row => {
        const text = row.textContent.toLowerCase();
        row.style.display = text.includes(searchValue.toLowerCase()) ? '' : 'none';
    });
}

function filterGrid(type, searchValue) {
    const cards = document.querySelectorAll(`#${type}-grid .product-card`);
    cards.forEach(card => {
        const text = card.textContent.toLowerCase();
        card.style.display = text.includes(searchValue.toLowerCase()) ? '' : 'none';
    });
}

// Action functions
function editEmployee(id) {
    alert(`✏️ Édition de l'employé ${id}`);
}

function deleteEmployee(id) {
    if (confirm(`⚠️ Confirmez la suppression de l'employé ${id} ?`)) {
        appData.employees = appData.employees.filter(e => e.id !== id);
        loadEmployeesData();
        showNotification(`✅ Employé supprimé avec succès !`);
    }
}

function editStock(id) {
    alert(`✏️ Édition du produit #${id}`);
}

function deleteStock(id) {
    if (confirm('⚠️ Confirmez la suppression ?')) {
        appData.stock = appData.stock.filter(s => s.id !== id);
        loadStockData();
    }
}

function editClient(id) {
    alert(`✏️ Édition du client #${id}`);
}

function deleteClient(id) {
    if (confirm('⚠️ Confirmez la suppression ?')) {
        appData.clients = appData.clients.filter(c => c.clientId !== id);
        loadClientsData();
    }
}

function editOrder(id) {
    alert(`✏️ Édition de la commande ${id}`);
}

function deleteOrder(id) {
    if (confirm('⚠️ Confirmez la suppression ?')) {
        appData.orders = appData.orders.filter(o => o.orderId !== id);
        loadOrdersData();
    }
}