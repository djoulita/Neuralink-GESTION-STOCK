const clients = [];

export const addClient = (client) => {
    clients.push(client);
};

export const updateClient = (clientId, updatedClient) => {
    const index = clients.findIndex(client => client.id === clientId);
    if (index !== -1) {
        clients[index] = { ...clients[index], ...updatedClient };
    }
};

export const deleteClient = (clientId) => {
    const index = clients.findIndex(client => client.id === clientId);
    if (index !== -1) {
        clients.splice(index, 1);
    }
};

export const getClients = () => {
    return clients;
};