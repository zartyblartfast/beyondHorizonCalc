"""Inspect and independently evaluate the reference workbook's formula subset.
This does NOT claim an Excel/LibreOffice recalculation or modify the workbook.
"""
import ast
import math
import operator
import re
import zipfile
import xml.etree.ElementTree as ET

path = 'assets/panoramic/Horizon-calculations.xlsx'
ns = {'s': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}
with zipfile.ZipFile(path) as z:
    root = ET.fromstring(z.read('xl/worksheets/sheet1.xml'))
cells = {c.attrib['r']: c for c in root.findall('.//s:c', ns)}
formulas = {key: c.findtext('s:f', default='', namespaces=ns) for key, c in cells.items() if c.find('s:f', ns) is not None}
print('Workbook formulas:', formulas)
functions = {'SQRT': math.sqrt, 'ATAN': math.atan, 'TAN': math.tan,
             'RADIANS': math.radians, 'DEGREES': math.degrees, 'PI': lambda: math.pi,
             'COUNT': lambda *v: sum(isinstance(x, (int, float)) for x in v),
             'AND': lambda *v: all(v), 'OR': lambda *v: any(v), 'MOD': operator.mod}
ops = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv, ast.Pow: operator.pow}

def calculate(overrides):
    memo = dict(overrides)
    def cell(key):
        if key in memo:
            return memo[key]
        if key in formulas:
            expression = re.sub(r'(?<![<>=])=(?!=)', '==', formulas[key].replace('$', '').replace('^', '**'))
            tree = ast.parse(expression, mode='eval')
            value = visit(tree.body)
        else:
            value = float(cells[key].findtext('s:v', default='nan', namespaces=ns))
        memo[key] = value
        return value
    def visit(node):
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float, str)):
            return node.value
        if isinstance(node, ast.Compare) and len(node.ops) == 1:
            comparisons = {ast.Eq: operator.eq, ast.GtE: operator.ge, ast.LtE: operator.le}
            return comparisons[type(node.ops[0])](visit(node.left), visit(node.comparators[0]))
        if isinstance(node, ast.Name) and re.fullmatch('[A-Z]+[0-9]+', node.id):
            return cell(node.id)
        if isinstance(node, ast.BinOp) and type(node.op) in ops:
            return ops[type(node.op)](visit(node.left), visit(node.right))
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
            if node.func.id == 'IF':
                return visit(node.args[1] if visit(node.args[0]) else node.args[2])
            if node.func.id == 'IFERROR':
                try:
                    return visit(node.args[0])
                except (ValueError, ZeroDivisionError):
                    return visit(node.args[1])
            if node.func.id in functions:
                return functions[node.func.id](*(visit(a) for a in node.args))
        raise ValueError(ast.dump(node))
    return {key: cell(key) for key in formulas}

for ft in (10000,35000,40000,100000):
    results=calculate({'C6':ft,'C7':35,'C8':90})
    print(ft,results)
# At defaults every formula independently agrees with its stored cached value.
for key,value in calculate({}).items():
    cached=cells[key].findtext('s:v',default='',namespaces=ns)
    if isinstance(value, str):
        assert value == cached, (key,value,cached)
    else:
        assert math.isclose(value,float(cached),rel_tol=1e-12,abs_tol=1e-12),(key,value,cached)
print('All formula cells independently evaluated; default caches agree. No spreadsheet application was run.')
