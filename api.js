const apiBaseUrl = 'https://api.neuralinkgestion.com';

async function fetchData(endpoint) {
    const response = await fetch(`${apiBaseUrl}/${endpoint}`);
    if (!response.ok) {
        throw new Error('Network response was not ok');
    }
    return response.json();
}

async function postData(endpoint, data) {
    const response = await fetch(`${apiBaseUrl}/${endpoint}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(data),
    });
    if (!response.ok) {
        throw new Error('Network response was not ok');
    }
    return response.json();
}

async function updateData(endpoint, data) {
    const response = await fetch(`${apiBaseUrl}/${endpoint}`, {
        method: 'PUT',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(data),
    });
    if (!response.ok) {
        throw new Error('Network response was not ok');
    }
    return response.json();
}

async function deleteData(endpoint) {
    const response = await fetch(`${apiBaseUrl}/${endpoint}`, {
        method: 'DELETE',
    });
    if (!response.ok) {
        throw new Error('Network response was not ok');
    }
    return response.json();
}

export { fetchData, postData, updateData, deleteData };