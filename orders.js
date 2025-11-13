const orders = [];

function addOrder(order) {
    orders.push(order);
}

function updateOrder(orderId, updatedOrder) {
    const index = orders.findIndex(order => order.id === orderId);
    if (index !== -1) {
        orders[index] = { ...orders[index], ...updatedOrder };
    }
}

function deleteOrder(orderId) {
    const index = orders.findIndex(order => order.id === orderId);
    if (index !== -1) {
        orders.splice(index, 1);
    }
}

function getOrder(orderId) {
    return orders.find(order => order.id === orderId);
}

function getAllOrders() {
    return orders;
}

function calculateTotal(orderId) {
    const order = getOrder(orderId);
    if (order) {
        return order.items.reduce((total, item) => total + item.price * item.quantity, 0);
    }
    return 0;
}

export { addOrder, updateOrder, deleteOrder, getOrder, getAllOrders, calculateTotal };