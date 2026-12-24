CREATE DATABASE IF NOT EXISTS module6_joins_lab;
USE module6_joins_lab;
SHOW DATABASES;

-- Drop existing tables in reverse dependency order if re-running
DROP TABLE IF EXISTS employee_projects;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- 1. Departments Table
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    location VARCHAR(50) NOT NULL,
    annual_budget DECIMAL(12, 2)
);

-- 2. Employees Table (includes self-referencing manager_id & nullable dept_id)
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    job_role VARCHAR(50),
    salary DECIMAL(10, 2) NOT NULL,
    dept_id INT NULL,
    manager_id INT NULL,
    hire_date DATE,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
);

-- 3. Projects Table (includes nullable dept_id for unassigned projects)
CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    dept_id INT NULL,
    budget DECIMAL(12, 2),
    status VARCHAR(30),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- 4. Employee_Projects Junction Table (Many-to-Many relationship)
CREATE TABLE employee_projects (
    emp_id INT,
    project_id INT,
    assigned_role VARCHAR(50),
    hours_logged INT,
    PRIMARY KEY (emp_id, project_id),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id),
    FOREIGN KEY (project_id) REFERENCES projects(project_id)
);


-- Note: Dept 50 (Legal) has NO employees and NO projects
INSERT INTO departments (dept_id, dept_name, location, annual_budget) VALUES
(10, 'IT & Engineering', 'Bengaluru', 1500000.00),
(20, 'Sales & Growth', 'Mumbai', 1200000.00),
(30, 'Human Resources', 'Delhi', 500000.00),
(40, 'Finance', 'Hyderabad', 800000.00),
(50, 'Legal & Compliance', 'Kolkata', 450000.00);

-- Note: Emp 101 has NULL manager_id (VP); Emp 110 has NULL dept_id (Unassigned Contractor)
INSERT INTO employees (emp_id, full_name, job_role, salary, dept_id, manager_id, hire_date) VALUES
(101, 'Rajeshwari Nair', 'VP of Operations', 145000.00, 10, NULL, '2019-04-10'),
(102, 'Aarav Sharma', 'Engineering Lead', 110000.00, 10, 101, '2020-06-15'),
(103, 'Priya Verma', 'Senior Data Engineer', 92000.00, 10, 102, '2021-08-01'),
(104, 'Rohan Das', 'Backend Developer', 68000.00, 10, 102, '2023-01-20'),
(105, 'Neha Kapoor', 'Sales Director', 115000.00, 20, 101, '2020-02-11'),
(106, 'Vikram Singh', 'Account Executive', 74000.00, 20, 105, '2022-05-18'),
(107, 'Ananya Roy', 'Sales Representative', 54000.00, 20, 105, '2023-09-12'),
(108, 'Meera Menon', 'HR Manager', 82000.00, 30, 101, '2021-03-25'),
(109, 'Divya Patel', 'Financial Controller', 95000.00, 40, 101, '2021-11-05'),
(110, 'Kabir Malhotra', 'External Consultant', 60000.00, NULL, 101, '2024-02-01');

-- Note: Project 505 has NULL dept_id (Unassigned R&D Initiative)
INSERT INTO projects (project_id, project_name, dept_id, budget, status) VALUES
(501, 'Cloud Migration 2.0', 10, 400000.00, 'Active'),
(502, 'AI Customer Chatbot', 10, 250000.00, 'Active'),
(503, 'Enterprise CRM Rollout', 20, 300000.00, 'Active'),
(504, 'Annual Hiring Drive', 30, 120000.00, 'Completed'),
(505, 'Quantum R&D Sandbox', NULL, 500000.00, 'Planning');

-- Note: Employees 107, 109, 110 are not assigned to any project; Project 505 has no staff
INSERT INTO employee_projects (emp_id, project_id, assigned_role, hours_logged) VALUES
(102, 501, 'Project Architect', 160),
(103, 501, 'Data Pipeline Lead', 140),
(104, 501, 'API Developer', 180),
(103, 502, 'ML Engineer', 120),
(104, 502, 'Backend Support', 90),
(105, 503, 'Executive Sponsor', 60),
(106, 503, 'CRM Specialist', 150),
(108, 504, 'Recruitment Lead', 110);



-- Verify raw tables
SELECT * FROM departments;
SELECT * FROM employees;
SELECT * FROM projects;
SELECT * FROM employee_projects;

##Query 1: Basic INNER JOIN - Fetch employees with their department name & location

SELECT 
    e.emp_id,
    e.full_name,
    e.job_role,
    d.dept_name,
    d.location
FROM employees e
INNER JOIN departments d 
ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

##Query 2: INNER JOIN with WHERE filter - Active projects in IT & Engineering
SELECT 
    p.project_id,
    p.project_name,
    p.budget,
    d.dept_name
FROM projects p
INNER JOIN departments d 
ON p.dept_id = d.dept_id
WHERE d.dept_name = 'IT & Engineering' AND p.status = 'Active';

##Query 3: INNER JOIN with Aggregation - Department headcount & total payroll
SELECT 
    d.dept_name,
    COUNT(e.emp_id) AS employee_count,
    SUM(e.salary) AS total_salary,
    ROUND(AVG(e.salary), 2) AS avg_salary
FROM departments d
INNER JOIN employees e 
ON d.dept_id = e.dept_id
GROUP BY d.dept_name
ORDER BY total_salary DESC;

 ##Query 4: Basic LEFT JOIN - List ALL employees including unassigned contractors
SELECT 
    e.emp_id,
    e.full_name,
    e.job_role,
    COALESCE(d.dept_name, 'Unassigned') AS department_name
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

## Query 5: LEFT JOIN (Departments -> Employees) - Show all departments even if empty
## Note: COUNT(e.emp_id) returns 0 for Legal & Compliance; COUNT(*) would wrongly return 1.
SELECT 
    d.dept_id,
    d.dept_name,
    d.location,
    COUNT(e.emp_id) AS total_staff
FROM departments d
LEFT JOIN employees e 
ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name, d.location
ORDER BY total_staff DESC ;

## Query 6: LEFT ANTI-JOIN - Find departments that currently have ZERO employees
SELECT 
    d.dept_id,
    d.dept_name,
    d.location
FROM departments d
LEFT JOIN employees e
 ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL;

##Query 7: LEFT ANTI-JOIN - Find employees not assigned to ANY project
SELECT 
    e.emp_id,
     e.full_name,
     e.job_role,
     e.salary
FROM employees e
LEFT JOIN employee_projects ep
 ON e.emp_id = ep.emp_id
WHERE ep.project_id IS NULL;

-- Query 8: LEFT JOIN with ON vs WHERE condition placement
-- Scenario: Show ALL departments, and count only high earners (salary > 90,000) per dept
SELECT 
    d.dept_name,
    COUNT(e.emp_id) AS high_earners_count
FROM departments d
LEFT JOIN employees e 
 ON d.dept_id = e.dept_id AND e.salary > 90000
GROUP BY d.dept_name
ORDER BY high_earners_count DESC;


-- Query 9: Basic RIGHT JOIN - List ALL projects even if no department owns them
SELECT 
    p.project_id,
    p.project_name,
    p.status,
    COALESCE(d.dept_name, 'No Department Assigned') AS owning_department
FROM departments d
RIGHT JOIN projects p 
ON d.dept_id = p.dept_id
ORDER BY p.project_id;


-- Query 10: RIGHT ANTI-JOIN - Find projects with no assigned department
SELECT 
    p.project_id,
    p.project_name,
    p.budget
FROM departments d
RIGHT JOIN projects p 
ON d.dept_id = p.dept_id
WHERE d.dept_id IS NULL;

-- Query 11: RIGHT JOIN (Employees -> Departments) - Preserve all departments on the right
SELECT 
    d.dept_name,
    e.full_name,
    e.salary
FROM employees e
RIGHT JOIN departments d 
ON e.dept_id = d.dept_id
ORDER BY d.dept_name, e.salary DESC;

-- Query 12: Basic SELF JOIN - Employee and their direct Manager (excludes top boss)
SELECT 
    emp.emp_id,
    emp.full_name AS employee_name,
    emp.job_role AS employee_role,
    mgr.full_name AS manager_name,
    mgr.job_role AS manager_role
FROM employees emp
INNER JOIN employees mgr 
ON emp.manager_id = mgr.emp_id
ORDER BY mgr.emp_id, emp.emp_id;

-- Query 13: LEFT SELF JOIN - Complete org chart including VP with no manager
SELECT 
    emp.emp_id,
    emp.full_name AS employee_name,
    COALESCE(mgr.full_name, 'Top Executive (No Manager)') AS reports_to
FROM employees emp
LEFT JOIN employees mgr 
ON emp.manager_id = mgr.emp_id
ORDER BY emp.emp_id;

-- Query 14: SELF JOIN with Comparison - Employees earning MORE than their manager
SELECT 
    emp.full_name AS employee_name,
    emp.salary AS employee_salary,
    mgr.full_name AS manager_name,
    mgr.salary AS manager_salary
FROM employees emp
INNER JOIN employees mgr 
ON emp.manager_id = mgr.emp_id
WHERE emp.salary > mgr.salary;

-- Query 15: SELF JOIN with Aggregation - Count direct reports per manager
SELECT 
    mgr.emp_id AS manager_id,
    mgr.full_name AS manager_name,
    COUNT(emp.emp_id) AS direct_reports_count
FROM employees mgr
INNER JOIN employees emp 
ON mgr.emp_id = emp.manager_id
GROUP BY mgr.emp_id, mgr.full_name
ORDER BY direct_reports_count DESC;

-- Query 16: Basic CROSS JOIN - Generate all possible Department x Project pairings
SELECT 
    d.dept_name,
    p.project_name
FROM departments d
CROSS JOIN projects p
ORDER BY d.dept_name, p.project_name;


-- Query 17: Filtered CROSS JOIN - Pair every department with 'Active' projects only
SELECT 
    d.dept_name,
    d.location,
    p.project_name,
    p.budget
FROM departments d
CROSS JOIN projects p
WHERE p.status = 'Active'
ORDER BY d.dept_name, p.project_id;

-- Query 18: 3-Table JOIN - Employee name, Project name, Assigned Role & Hours Logged
SELECT 
    e.full_name,
    p.project_name,
    ep.assigned_role,
    ep.hours_logged
FROM employees e
INNER JOIN employee_projects ep 
ON e.emp_id = ep.emp_id
INNER JOIN projects p 
ON ep.project_id = p.project_id
ORDER BY p.project_name, ep.hours_logged DESC;

-- Query 19: 4-Table JOIN - Full visibility across Employees, Departments, & Projects
SELECT 
    e.full_name AS employee_name,
    d.dept_name AS employee_department,
    p.project_name,
    ep.assigned_role,
    ep.hours_logged
FROM employees e
INNER JOIN departments d 
ON e.dept_id = d.dept_id
INNER JOIN employee_projects ep 
ON e.emp_id = ep.emp_id
INNER JOIN projects p 
ON ep.project_id = p.project_id
ORDER BY d.dept_name, e.full_name;

-- Query 20: Multi-Table LEFT JOIN + GROUP BY + HAVING - Total hours per project
-- Includes projects with 0 hours logged (e.g., Quantum R&D Sandbox)
SELECT 
    p.project_id,
    p.project_name,
    COALESCE(d.dept_name, 'Unassigned') AS department,
    COUNT(ep.emp_id) AS team_size,
    COALESCE(SUM(ep.hours_logged), 0) AS total_hours_logged
FROM projects p
LEFT JOIN departments d 
ON p.dept_id = d.dept_id
LEFT JOIN employee_projects ep 
ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name, d.dept_name
HAVING COALESCE(SUM(ep.hours_logged), 0) >= 0
ORDER BY total_hours_logged DESC;



