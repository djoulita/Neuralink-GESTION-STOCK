const employees = [];

const addEmployee = (employee) => {
    employees.push(employee);
};

const updateEmployee = (id, updatedInfo) => {
    const index = employees.findIndex(emp => emp.id === id);
    if (index !== -1) {
        employees[index] = { ...employees[index], ...updatedInfo };
    }
};

const deleteEmployee = (id) => {
    const index = employees.findIndex(emp => emp.id === id);
    if (index !== -1) {
        employees.splice(index, 1);
    }
};

const getEmployees = () => {
    return employees;
};

export { addEmployee, updateEmployee, deleteEmployee, getEmployees };