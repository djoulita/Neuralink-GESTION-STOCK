const stockItems = [];

const addStockItem = (item) => {
    stockItems.push(item);
    updateStockDisplay();
};

const updateStockItem = (index, updatedItem) => {
    if (index >= 0 && index < stockItems.length) {
        stockItems[index] = updatedItem;
        updateStockDisplay();
    }
};

const deleteStockItem = (index) => {
    if (index >= 0 && index < stockItems.length) {
        stockItems.splice(index, 1);
        updateStockDisplay();
    }
};

const updateStockDisplay = () => {
    const stockList = document.getElementById('stock-list');
    stockList.innerHTML = '';
    stockItems.forEach((item, index) => {
        const stockElement = document.createElement('div');
        stockElement.className = 'stock-item';
        stockElement.innerHTML = `
            <h3>${item.name}</h3>
            <p>Quantity: ${item.quantity}</p>
            <p>Price: $${item.price}</p>
            <button onclick="deleteStockItem(${index})">Delete</button>
            <button onclick="showUpdateStockForm(${index})">Update</button>
        `;
        stockList.appendChild(stockElement);
    });
};

const showUpdateStockForm = (index) => {
    const item = stockItems[index];
    document.getElementById('update-stock-name').value = item.name;
    document.getElementById('update-stock-quantity').value = item.quantity;
    document.getElementById('update-stock-price').value = item.price;
    document.getElementById('update-stock-index').value = index;
};

const submitUpdateStockForm = () => {
    const index = document.getElementById('update-stock-index').value;
    const updatedItem = {
        name: document.getElementById('update-stock-name').value,
        quantity: document.getElementById('update-stock-quantity').value,
        price: document.getElementById('update-stock-price').value,
    };
    updateStockItem(index, updatedItem);
};

export { addStockItem, updateStockItem, deleteStockItem, updateStockDisplay };