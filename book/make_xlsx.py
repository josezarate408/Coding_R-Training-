"""Excel version of the messy survey: a title and note sit above the header, and there are three sheets."""
import csv, os
from openpyxl import Workbook
from openpyxl.styles import Font
D = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'data')
wb = Workbook(); ws = wb.active; ws.title = 'Survey'
ws.append(['Student Wellness Survey, Spring 2026']); ws['A1'].font = Font(bold=True, size=14)
ws.append(['Exported by the front office. Practice data: not real students.']); ws.append([])
def num(v):
    try: return float(v) if '.' in v else int(v)
    except ValueError: return v or None
def put(ws, f):
    for i, r in enumerate(csv.reader(open(os.path.join(D, f)))): ws.append(r if i == 0 else [num(v) for v in r])
put(ws, 'messy_survey.csv')
for c in ws[4]: c.font = Font(bold=True)
put(wb.create_sheet('Schools'), 'schools.csv'); put(wb.create_sheet('Visits'), 'counselor_visits.csv')
for s in wb:
    for col in 'ABCDEFGHIJKLMN': s.column_dimensions[col].width = 17
wb.save(os.path.join(D, 'messy_survey.xlsx'))
