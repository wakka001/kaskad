// Белый список таблиц и столбцов: только эти имена попадают в SQL.
// Порядок важен: сначала родительские таблицы, затем зависимые (используется при переносе).
module.exports = {
  customers: { pk: 'customers_id', cols: ['organisation_name', 'name', 'surname', 'patronymic', 'phone', 'email', 'address'] },
  employees: { pk: 'employees_id', cols: ['name', 'surname', 'patronymic', 'position', 'phone', 'email'] },
  suppliers: { pk: 'suppliers_id', cols: ['name', 'phone', 'address', 'email'] },
  projects: { pk: 'projects_id', cols: ['name', 'address', 'start_date', 'stop_date', 'budget', 'spent', 'status', 'customers_id'] },
  contracts: { pk: 'contracts_id', cols: ['number', 'satart_date', 'stop_date', 'amount', 'status', 'customers_id', 'projects_id'], aliases: { start_date: 'satart_date' } },
  types: { pk: 'types_id', cols: ['name', 'base_prise', 'description', 'contracts_id'] },
  materials: { pk: 'materials_id', cols: ['name', 'unit', 'quantiti_in_stock', 'unit_price', 'suppliers_id', 'projects_id'], aliases: { quantiiti_in_stock: 'quantiti_in_stock' } },
  equipment: { pk: 'equipment_id', cols: ['name', 'number', 'type', 'condition', 'status', 'projects_id'] },
  work: { pk: 'work_id', cols: ['start_date', 'stop_date', 'hours', 'cost', 'projects_id', 'employees_id'] },
};
