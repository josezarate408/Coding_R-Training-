"""Writes "What each piece means": every piece of every example, in plain English.
The build stops if a piece has no explanation, so nothing is skipped. Add missing ones to the lists below."""
import html, json, os, re, subprocess, tempfile
B = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(B)
FN = {k: v[0] for k, v in json.load(open(f'{ROOT}/assets/dictionary.json')).items()}
FN.update({'element_blank': 'Means "draw nothing here."', 'to_minutes': 'The function we made ourselves. It turns hours into minutes.', 'format_p': 'The function we made ourselves. It writes p values the APA way.',
           'raed.csv': 'A typo for read.csv, so R can\'t find it.', 'rond': 'A typo for round.', 'table': 'Counts how many times each value appears.', 'summary': 'A quick summary of a column.'})

# arguments: function.argument (or *.argument for any function). {v} is the value.
ARG = {
 '*.na.rm': '"NA remove." TRUE means skip the missing values.',
 '*..by': 'Do this separately for each group in the column named here.', '*.by': 'The column that both tables share, used to match the rows.',
 'slice_max.by': 'Do this separately for each group in this column.', 'seq.by': 'The size of each step.',
 'summarise..groups': '"drop" means take the groups apart when finished.', 'case_when..default': 'What to use when none of the rules above fit.', 'distinct..keep_all': 'TRUE means keep all the other columns too.',
 'aes.x': 'What goes across the bottom of the graph (the x axis).', 'aes.y': 'What goes up the side (the y axis).', 'aes.color': 'The column that decides the color.', 'aes.fill': 'The column that decides the inside color.', 'aes.group': 'Which points belong together on one line.',
 'align.align': 'Where the text sits: left, center or right.', '*.part': 'Which part of the table to change: "header" (top), "body" (the rows) or "all".', '*.j': 'Which columns to change.', '*.i': 'Which rows to change.', 'compose.value': 'What to write in that cell.',
 'apa_table.number': 'The table number.', 'apa_table.title': 'The title shown under the number.', 'apa_table.note': 'The note shown under the table.',
 'coord_cartesian.ylim': 'The lowest and highest value to show on the y axis.', 'count.sort': 'TRUE means put the biggest count first.', 'facet_wrap.labeller': 'How to write the label on each panel.', 'factor.levels': 'The categories, in the order you want.',
 'geom_bar.position': 'How to arrange the colors in a bar. "fill" stretches every bar to 100%.', '*.alpha': 'How see-through it is: 0 is invisible, 1 is solid.', '*.fill': 'The color inside the shape.', '*.color': 'The color of the points, lines or outline.',
 'geom_boxplot.outlier.shape': 'NA means don\'t draw the unusual points separately.', 'geom_boxplot.show.legend': 'FALSE means no legend.', 'geom_col.width': 'How wide the bars are. 1 means they touch.', 'geom_histogram.binwidth': 'How much of the axis each bar covers.',
 'geom_jitter.width': 'How far points may move sideways.', 'geom_jitter.height': 'How far points may move up or down.', 'geom_line.linewidth': 'How thick the line is.', 'geom_point.size': 'How big the points are.',
 'geom_smooth.method': '"lm" means a straight line (short for "linear model").', 'geom_smooth.se': 'FALSE hides the grey band around the line.',
 'ggsave.plot': 'Which graph to save.', 'ggsave.width': 'Width in inches.', 'ggsave.height': 'Height in inches.', 'ggsave.dpi': 'Sharpness: dots per inch. 300 is good for print.',
 'labs.title': 'The title of the graph.', 'labs.x': 'The label under the x axis.', 'labs.y': 'The label beside the y axis.', 'labs.color': 'The title of the color legend.', 'labs.caption': 'Small text at the bottom of the graph.',
 'matrix.nrow': 'The number of rows.', 'matrix.dimnames': 'The names of the rows, then the columns.', 'month.label': 'TRUE gives a name like Mar, not the number 3.', 'wday.label': 'TRUE gives a name like Tue, not a number.', 'parse_date_time.orders': 'The date styles to try, in order.',
 'pivot_longer.cols': 'Which columns to stack.', 'pivot_longer.names_to': 'The name of the new column that will hold the old column names.', 'pivot_longer.values_to': 'The name of the new column that will hold the values.', 'pivot_longer.names_prefix': 'Text to cut off the front of the old names.',
 'pivot_wider.names_from': 'The column whose values become the new column names.', 'pivot_wider.values_from': 'The column whose values fill the new columns.',
 'read_csv.na': 'Everything to treat as a missing answer.', 'read_excel.sheet': 'Which sheet (tab) to read.', 'read_excel.skip': 'How many rows to ignore at the top.', 'rep.times': 'How many times to repeat it.', 'round.digits': 'How many digits to keep after the decimal point.',
 'save_as_docx.path': 'The name of the Word file to create.', 'scale_color_manual.values': 'The colors to use, one for each group.', 'scale_y_continuous.labels': 'How to write the numbers on the axis.',
 'separate_wider_delim.delim': 'Where to cut the text.', 'separate_wider_delim.names': 'Names for the new columns, in order.', 'theme.axis.text.y': 'The numbers beside the y axis.', 'theme.legend.position': 'Where to put the legend.', 'theme_minimal.base_size': 'The size of all the text.',
}
NAMING = {'mutate': 'The column to make or change. What comes after = goes into it.', 'summarise': 'A name you choose for this result.', 'tibble': 'A column name. Its values come after the =.', 'list': 'A name for this piece of the list.', 'c': 'A name for this value.',
          'rename': 'The new name.', 'select': 'A new name for the column, given while picking it.', 'data.frame': 'A column name.'}

# objects and columns
OBJ = {
 'nightly': 'The average hours per night.',
 'sleep': 'Hours of sleep.', 'screen_time': 'The screen time.', 'hours': 'The hours we stored.', 'x': 'The numbers we stored as x.', 'grades': 'The grades we stored.', 'grade': 'The grade: 6, 7 or 8.', 'stress': 'The stress scores.', 'city': 'The city.', 'langs': 'The list of languages.', 'gap': 'How many hours short of 7.', 'h': 'Whatever number you hand to the function.',
 'student': 'The student we stored.', 'step1': 'The result of the first step.', 'step2': 'The result of the second step.', 'step3': 'The result of the third step.', 'answer': 'The result we stored.', 'tired': 'The table of tired students.',
 'Sleep': 'With a capital S. R sees a different name from sleep, and it doesn\'t exist.', 'to_minutes': 'It turns hours into minutes.', 'format_p': 'It writes p values the APA way.', 'slep': 'A typo for sleep, so R can\'t find it.', 'Lincoln': 'No quotes, so R looks for an object with this name.',
 'students': 'Our small table of students.', 'answers': 'Our small table of answers.', 'reply': 'The column with each person\'s answer.', 'name': 'The student\'s name.', 'visits': 'The table of counselor visits, one row per visit.', 'grade_f': 'The grades, stored as a factor.', 'm': 'The grid we stored.',
 'raw': 'The original messy table. We never change it.', 'from_excel': 'The table read from Excel.', 'School': 'The school column, before cleaning its name.', '`Student ID`': 'The student ID column. Backticks are needed because of the space.', '`Sleep (hrs)`': 'The sleep column. Backticks are needed because of the space and parentheses.', '`Stress Fall`': 'The fall stress column. Backticks are needed because of the space.', '`Survey Date`': 'The date column. Backticks are needed because of the space.', '`Home Language`': 'The language column. Backticks are needed because of the space.',
 'GRADE': 'The grade column, before cleaning its name.', 'survey': 'The survey table, one row per student.', 'key': 'The answer key: the correct clean table.', 'mine': 'Your own cleaned table.', 'schools': 'The table of schools, one row each.',
 'student_id': 'The column with each student\'s ID.', 'student_name': 'The column with each student\'s name.', 'school': 'The column with the school\'s name.', 'gender': 'The gender column.', 'home_language': 'The column with the language spoken at home.', 'survey_date': 'The day the student took the survey.', 'sleep_hours': 'Hours of sleep per night.', 'sleep_hrs': 'The old name of the sleep column.', 'screen_hours': 'Hours of screen time per day.',
 'stress_fall': 'Stress in the fall, from 1 to 10.', 'stress_spring': 'Stress in the spring, from 1 to 10.', 'help_seeking': 'How likely the student is to ask for help, from 1 to 5.', 'gpa': 'Grade point average, from 0 to 4.', 'in_program': 'In the wellness program? Yes or No.',
 'fences': 'The small table holding our two limits.', 'low': 'The lower limit.', 'high': 'The upper limit.', 'q1': 'The value a quarter of students fall below.', 'q3': 'The value three quarters of students fall below.',
 'stress_change': 'Spring stress minus fall stress.', 'short_sleep': 'TRUE if the student sleeps under 7 hours.', 'mean_sleep': 'The average sleep we worked out one step earlier.', 'sleep_8th': 'The finished table for 8th graders.',
 'counselors': 'How many counselors the school has.', 'visit_counts': 'A table with the number of visits per student.', 'survey_plus': 'The survey with visit counts added.', 'n_visits': 'How many visits.', 'minutes': 'How many minutes.', 'wide': 'The wide version of the table.', 'long': 'The long version of the table.', 'season': 'Fall or spring.', 'support': 'The label we made for each student.', 'school_mean': 'The average for that student\'s school.', 'vs_school': 'How far the student is from the school average.',
 'visit_date': 'The day of the visit.', 'month': 'The month.', 'weekday': 'The day of the week.', 'topic': 'What the visit was about.', 'last_name': 'The new last name column.', 'first_name': 'The new first name column.', 'area': 'The first half of the topic.', 'label': 'The text we just built.', 'referral': 'Who sent the student.', 'source': 'Where the referral came from.', 'teacher': 'The teacher\'s name.', 'visited': 'TRUE if the student visited at least once.', 'pct_visited': 'The percent who visited.', 'n': 'The number of rows, or people.',
 'p': 'The graph we stored.', 'avg': 'The average we worked out.', 'percent': 'The percent.', 'descriptives': 'The table of descriptive statistics.', 'Measure': 'The column that says which variable the row is about.', 'value': 'The column holding the numbers.', 'M': 'The mean.', 'SD': 'The standard deviation.', 'table1': 'The numbers for Table 1.', 'table2': 'The numbers for Table 2.', 'table3': 'The numbers for Table 3.', 'apa1': 'The finished APA Table 1.', 'apa2': 'The finished APA Table 2.', 'apa3': 'The finished APA Table 3.',
 'participants': 'The counts and percents for each group.', 'variable': 'The column that says which variable it is.', 'Characteristic': 'The column with the group names.', 'headings': 'The three heading rows.', 'is_heading': 'TRUE for heading rows, FALSE for the others.', '`%`': 'The percent column. Backticks, because % is a symbol.', 'means': 'The table of means for each group.', 'm_sd': 'The mean and SD, written together.', 'tests': 'The table of t test results.', 'result': 'The full t test result for each row.', 'statistic': 'The t value inside the result.', 'parameter': 'The degrees of freedom inside the result.', 'p.value': 'The p value inside the result.', 't': 'The t value.', 'df': 'The degrees of freedom.', 'Yes': 'The column for students in the program.', 'No': 'The column for students not in the program.',
 'is.numeric': 'A test: is it a number? No ( ) because we hand over the test itself.', 'round': 'The rounding function. No ( ) because we hand over the function itself.', 'label_both': 'A ready-made style: shows the column name and its value.',
 # challenges
 'screen_minutes': 'The screen time in minutes.', 'total': 'The total we stored.', 'nights': 'The number of nights.', 'second': 'The second language.', 'flag': 'TRUE for each student who meets both conditions.', 'how_many': 'How many are TRUE.', 'piped': 'The result of the pipe.', 'club': 'The table we built.', 'size': 'The sizes we stored.', 'size_f': 'The sizes, as a factor.', 'g': 'The table of counts.', 'd': 'The small practice table.', 'sleep_group': 'The label for each student.', 'top': 'The top students.', 'by_school': 'The summary for each school.', 'avg_sleep': 'The average sleep.', 'stress_means': 'The averages for each grade.', 'joined': 'The two tables, joined.', 'no_city': 'How many students have no city.', 'w': 'The wide table.', 'l': 'The long table.', 'quiz1': 'Scores on the first quiz.', 'quiz2': 'Scores on the second quiz.', 'v': 'The small table of visits.', 'when': 'The date column.', 'note': 'The column of notes.', 'room': 'The room number.', 'desc': 'The table we built.', 'p_apa': 'The p values, ready for a paper.',
}
CH = {('09', 'p'): 'The p value.', ('08', 'p'): 'The graph we stored.', ('08', 'percent'): 'Writes numbers as percents, so 0.5 becomes 50%.', ('05', 'screen_time'): 'The old name of the screen time column.', ('10', 'screen_time'): 'The old name of the screen time column.', ('01', 'screen_time'): 'The screen time we stored.',
      ('03', 'visits'): 'The number of visits.', ('03', 'students'): 'Our small table of students.', ('06', 'x'): 'Stands for one column at a time.', ('05', 'x'): 'Stands for one column at a time.', ('04', 'x'): 'Stands for one column at a time.', ('09', 'x'): 'Stands for one item or column at a time.', ('10', 'x'): 'Stands for one column at a time.', ('03', 'student'): 'The list about one student.', ('02', 'student'): 'The values about one student.', ('07', 'label'): 'The text we just built.'}
STR = {  # exact strings that need more than "text"
 '" Ms$"': 'Look for a space and Ms at the very end. $ means "the end."', '"^0"': 'A zero at the very start. ^ means "the start."', '"^y"': 'Starts with y.', '"^Eng$"': 'Exactly Eng: ^ is the start and $ is the end.', '"^Spansh$"': 'Exactly Spansh: ^ is the start and $ is the end.', '"[A-Za-z]"': 'Any letter, capital or lowercase.', '"^[a-z]+"': 'One or more lowercase letters at the start.', r'"(Ms|Mr)\\. [A-Za-z]+"': 'Ms or Mr, then a period, a space, and letters.', r'"\\d+"': 'One or more digits.',
 '"%.2f"': 'A pattern: write the number with 2 decimals.', '"%.1f"': 'A pattern: write the number with 1 decimal.', '"%.3f"': 'A pattern: write the number with 3 decimals.', '"%.2f (%.2f)"': 'A pattern with two slots: a number, then another in parentheses, each with 2 decimals.',
 r'"\u00a0\u00a0\u00a0"': 'Three spaces that Word won\'t remove. They make the indent.', '""': 'Empty text: quotes with nothing between them.', '"ymd"': 'Year, month, day.', '"mdy"': 'Month, day, year.', '"#459db9"': 'A color code (a blue).', '"steelblue"': 'The name of a color.', '"-99"': 'The code -99, as it was typed in the file.', '"seven"': 'The word to look for.'}
STRCTX = {'install.packages': 'The package to download. It needs quotes here.', 'read_csv': 'The path: which folder, then which file.', 'read_excel': 'The path: which folder, then which file.', 'excel_sheets': 'The path: which folder, then which file.', 'raed.csv': 'The file to read.', 'write_csv': 'The file to create.', 'source': 'The script to run.', 'list.files': 'The folder to look in.', 'ggsave': 'The file to create. The ending sets the type.', 'starts_with': 'The beginning to look for.', 'str_detect': 'The text to look for.', 'ymd': 'The date, as text.', 'mdy': 'The date, as text.', 'dmy': 'The date, as text.', 'replace_na': 'What to put in place of NA.', 'str_c': 'Text to glue in, exactly as written.', 'as_i': 'The text to make italic.', 'as_paragraph': 'Plain text for the cell.', 'if_else': 'The value to use.', 'case_when': 'Text to compare with, or the value to use (after ~).', 'rep': 'The value to repeat.', 'class': 'The value to check. In quotes, so it\'s text.', 'as.numeric': 'Text that we want as a number.', 'tribble': 'A value. Text needs quotes.'}
NUMCTX = {'round': 'With one number after a comma: how many digits to keep. Otherwise, the number to round.', 'sqrt': 'The number to take the root of.', 'head': 'How many rows to show.', 'tail': 'How many rows to show.', 'slice': 'Which row to keep.', 'filter': 'The number to compare with.', 'case_when': 'The number to compare with.', 'if_else': 'The number to compare with, or the value to use.', 'between': 'One end of the range.', 'quantile': 'The share: 0.25 is a quarter, 0.75 is three quarters.', 'c': 'One of the values.', 'days': 'How many days.', 'na_if': 'The code to turn into NA.', 'replace_na': 'What to put in place of NA.', 'seq': 'Where to start, then where to stop.', 'class': 'The value to check.', 'as.character': 'The number to turn into text.', 'as.numeric': 'The value to turn into a number.', 'to_minutes': 'The hours to convert.', 'tribble': 'A value. Numbers don\'t need quotes.', 'all': 'The number to compare with.', 'str_detect': '', 'sum': 'The number to compare with.', 'mutate': 'A number used in the calculation or question.', 'summarise': 'A number used in the calculation or question.', 'tibble': 'A value for the column.'}
OP = {'LEFT_ASSIGN': ('<-', '"Gets." Stores what\'s on the right under the name on the left.'), "'*'": ('*', 'Times.'), "'/'": ('/', 'Divided by.'), 'EQ': ('==', 'Is it equal to? Two signs, because it\'s a question.'), 'NE': ('!=', 'Is it different from?'), 'GT': ('>', 'Is it greater than?'), 'LT': ('<', 'Is it less than?'), 'GE': ('>=', 'Is it this much or more?'), 'LE': ('<=', 'Is it this much or less?'), 'AND': ('&', 'And. Both sides must be true.'), 'OR': ('|', 'Or. At least one side must be true.'), "'!'": ('!', 'Not. Flips TRUE and FALSE.'), "'$'": ('$', '"Get this piece." The table or list is on the left, and the column or piece is on the right.'), "'['": ('[ ]', 'Pick something out. What you want goes inside.'), 'LBB': ('[[ ]]', 'Open the list and take out what\'s inside.'), "'{'": ('{ }', 'Hold several lines together as one block.'), 'IF': ('if', 'Run the block only when the answer in ( ) is TRUE.'), 'FUNCTION': ('function', 'Make a new function. The names in ( ) are what it needs.'), "':'": (':', 'From this number to that one, counting by 1.'), 'PIPE': ('|>', 'R\'s own pipe. Also "and then."'), 'NS_GET': ('::', '"From this package."')}
CONST = {'NA': 'A missing value.', 'TRUE': 'Yes. No quotes needed.', 'FALSE': 'No. No quotes needed.', 'NULL': '"Nothing." Leaves this out.'}
GG = {'geom_', 'labs', 'theme', 'facet_', 'scale_', 'coord_'}
CMP = ('GT', 'LT', 'GE', 'LE', 'EQ', 'NE')
PART = {'"header"': 'Change only the top of the table (the headings).', '"body"': 'Change only the rows of data.', '"all"': 'Change the whole table.'}
missing = set()

def parse(items):
    with tempfile.TemporaryDirectory() as d:
        json.dump(items, open(f'{d}/i.json', 'w')); subprocess.run(['Rscript', f'{B}/pieces.R', f'{d}/i.json', f'{d}/o.json'], check=True)
        return {o['id']: o['tokens'] for o in json.load(open(f'{d}/o.json'))}

def explain(tok, code, cid):
    """[(line number, [(piece, meaning)])] and the set of punctuation used"""
    ch, seen, out, punct = cid[:2], set(), {}, set(); i = 0; T = tok
    at = lambda k: T[k] if 0 <= k < len(T) else {'kind': '', 'text': '', 'fn': '', 'arg': '', 'line': 0}
    def add(line, p, m):
        if m is None: missing.add((cid, p)); return
        out.setdefault(line, [])
        if (p, m) not in seen: seen.add((p, m)); out[line].append((p, m))
    def c_role(k):  # is this value inside a c() that picks positions, e.g. x[c(1, 3)]?
        while k >= 0 and not (T[k]['kind'] == 'SYMBOL_FUNCTION_CALL' and T[k]['text'] == 'c'): k -= 1
        return at(k - 1)['kind'] == "'['" or (at(k - 1)['kind'] == "','" and at(k - 1)['fn'] == '')
    while i < len(T):
        t, k, x, L, fn, arg = T[i], T[i]['kind'], T[i]['text'], T[i]['line'], T[i]['fn'], T[i]['arg']
        nx, pv = at(i + 1), at(i - 1); out.setdefault(L, [])
        if k == 'COMMENT': add(L, x, 'A note for people. R skips everything after #.')
        elif k == "','": punct.add(',')
        elif k in ("'('", "')'"):
            punct.add('(') if pv['kind'] == 'SYMBOL_FUNCTION_CALL' or k == "')'" else None
            if k == "'('" and pv['kind'] not in ('SYMBOL_FUNCTION_CALL', 'FUNCTION', "'\\\\'", 'IF'): add(L, '( )', 'With no function name in front: do this part first.')
        elif k in ("']'", "'}'", 'EQ_SUB', 'SYMBOL_PACKAGE'): pass
        elif k == 'SYMBOL_FUNCTION_CALL': add(L, x + '( )', FN.get(x))
        elif k == 'SYMBOL_SUB':
            key = f'{fn}.{x}'; val = at(i + 2); simple = val['kind'] in ('STR_CONST', 'NUM_CONST', 'NULL_CONST') and at(i + 3)['kind'] in ("','", "')'")
            if x == 'part' and val['text'] in PART: m = PART[val['text']]
            elif key == 'aes.color' and simple: m = 'The slip. Inside aes(), R expects a column here, not the name of a color.'
            elif fn == 'c' and simple and x in ('No', 'Yes'): m = f'The color for the {x} group.'
            elif simple and fn in ('c', 'list', 'tibble'): m = 'The name on the left, and the value that goes with it.'
            elif simple and fn in ('mutate', 'summarise') and not x.startswith('.'): m = 'The column on the left, and the value to put in it.'
            else: m = ARG.get(key) or (NAMING.get(fn) if x not in ('.by', '.groups') else None) or ARG.get('*.' + x)
            if m and simple and val['text'] == 'NULL': m += ' NULL means "leave it out."'
            if simple: add(L, f"{x} = {val['text']}", m); i += 3; 
            else: add(L, x + ' =', m); i += 2
            if simple and val['kind'] == 'STR_CONST': punct.add('"')
            continue
        elif k == "'\\\\'": add(L, '\\(x)', 'A tiny function with no name. It says "take one thing, call it x, and do this with it."'); i += 1; 
        elif k == 'SYMBOL_FORMALS':
            if pv['kind'] != "'('" or at(i - 2)['kind'] != "'\\\\'": add(L, x, 'A stand-in name for whatever you hand to the function.')
        elif k == 'SYMBOL':
            if nx['kind'] == 'LEFT_ASSIGN': add(L, x, 'The name we store the result under. ' + (CH.get((ch, x)) or OBJ.get(x) or '') if (OBJ.get(x) or CH.get((ch, x))) else None)
            elif fn == 'library': add(L, x, 'The package to load. No quotes needed.')
            elif pv['kind'] == "'~'" and fn == 'tribble': add(L, '~' + x, 'A column name. In tribble(), ~ marks the names.')
            elif fn == 'rename': add(L, x, 'The old name.')
            else: add(L, x, CH.get((ch, x)) or OBJ.get(x))
        elif k == 'STR_CONST':
            punct.add('"')
            if x in STR: m = STR[x]
            elif pv['kind'] == 'LEFT_ASSIGN': m = 'The text being stored.'
            elif pv['kind'] in CMP: m = 'The text to compare with.'
            elif pv['kind'] == "'~'": m = 'The value to use when the answer is yes.'
            elif fn == 'if_else': m = 'The value to use if the answer is ' + ('no.' if nx['kind'] == "')'" else 'yes.')
            elif fn == 'c' and c_role(i): m = 'The name of a column to pick.'
            elif x in ('"last_name"', '"first_name"', '"area"', '"detail"'): m = 'A name for a new column.'
            elif fn == 'c' and at(i - 1)['kind'] == 'EQ_SUB': m = 'The value that goes with that name.'
            elif fn == 'c': m = 'One of the values. It\'s text, so it has quotes.'
            elif fn == 'str_replace': m = 'What to look for.' if x in ('"Oceanview"',) else 'What to put in its place.'
            elif fn == 'class' and x == '"sleep"': m = 'The name of the piece we want.'
            elif fn == '' and pv['kind'] in ("'['", "','"): m = 'The row or column with this name.'
            else: m = STRCTX.get(fn, 'Text. The quotes say "use this as it is."')
            add(L, x, m)
        elif k in ('NUM_CONST', 'NULL_CONST'):
            if x in CONST: m = CONST[x]
            elif pv['kind'] == 'LEFT_ASSIGN': m = 'The number being stored.'
            elif fn == 'c' and pv['kind'] == "'-'" and x != '99': m = 'The number.'
            elif pv['kind'] in CMP: m = 'The number to compare with.'
            elif fn == 'c' and c_role(i): m = 'A position to pick.'
            elif fn == 'if_else': m = 'The value to use.'
            elif pv['kind'] == "'['" or (fn == '' and pv['kind'] == "','"): m = 'The position to pick.'
            elif fn == 'round': m = 'How many digits to keep after the decimal point.' if (pv['kind'] == "','" or (pv['kind'] == "'('" and nx['kind'] == "')'" and at(i - 3)['kind'] in ('SPECIAL', 'COMMENT'))) else ('Multiplying a share by 100 makes it a percent.' if x == '100' else 'The number to round.')
            elif x == '1.5': m = 'The usual multiplier for spotting outliers.'
            elif x == '100': m = 'Multiplying a share by 100 makes it a percent.'
            else: m = NUMCTX.get(fn, 'A number.')
            add(L, x, m)
        elif k == 'SPECIAL': add(L, x, {'%>%': 'The pipe: "and then." Passes the result to the next step.', '%in%': 'Is it one of these?', '%%': 'What\'s left over after dividing.', '%/%': 'How many whole times it fits.'}.get(x))
        elif k == "'+'": gg = nx['line'] > L or any(nx['text'].startswith(g) for g in GG); add(L, '+', 'Adds the next layer to the graph.' if gg else 'Plus.')
        elif k == "'-'":
            un = pv['kind'] in ("'('", "','", "'['", 'EQ_SUB', ''); 
            if un and nx['kind'] == 'NUM_CONST' and fn != '' : add(L, '-' + nx['text'], 'A negative number' + (': the code to turn into NA.' if fn == 'na_if' else '.')); i += 2; continue
            add(L, '-', ('"All except" what follows.' if un else 'Minus.'))
        elif k == "'~'":
            if fn == 'tribble': pass
            else: add(L, '~', '"By." One panel for each value of what follows.' if fn == 'facet_wrap' else '"By." Compares the left side across the groups on the right.' if fn == 't.test' else '"Then use." The question is on the left, and the value to use is on the right.')
        elif k in OP: add(L, *OP[k])
        else: missing.add((cid, k + ' ' + x))
        i += 1
    return out, punct

HAND = {'c(6, 7 8)': [('c( )', FN['c']), ('6, 7 8', 'Three values, but the comma between 7 and 8 is missing. That\'s the mistake R complains about.')]}
def block(tok, code, cid, open_=False, title='What each piece means'):
    def group(rows):  # 7, 6, 8 share one explanation
        g = []
        for a, b in rows:
            if g and g[-1][1] == b and b.startswith(('One of the values', 'A number.', 'A value', 'A position', 'The name of a column to', 'A name for a new')): g[-1][0] += ', ' + a
            else: g.append([a, b])
        return g
    lines = code.rstrip('\n').split('\n'); e = html.escape
    if code.strip() in HAND: P, punct = {1: HAND[code.strip()]}, {','}
    else: P, punct = explain(tok, code, cid)
    h = []
    for n, l in enumerate(lines, 1):
        if not l.strip(): continue
        rows = group(P.get(n, []))
        body = ''.join(f'<div><dt>{e(a)}</dt><dd>{e(b)}</dd></div>' for a, b in rows)
        if len(rows) == 1 and rows[0][0].startswith('#') and rows[0][0].strip() == l.strip(): h.append(f'<dl>{body}</dl>'); continue
        h.append(f'<p class="ln">{e(l.strip())}</p>' + (f'<dl>{body}</dl>' if rows else '<p class="same">Nothing new: these pieces are explained above.</p>' if re.search(r'\w', l) else '<p class="same">Closes what was opened above.</p>'))
    foot = [t for c, t in (('(', '<code>( )</code> after a function name holds what you give it'), (',', '<code>,</code> separates one thing from the next'), ('"', '<code>" "</code> marks text')) if c in punct]
    if foot: h.append('<p class="punct">Always the same: ' + '; '.join(foot) + '.</p>')
    return f'<details class="pieces"{" open" if open_ else ""}><summary>{title}</summary>{"".join(h)}</details>'

def check():
    if missing: raise SystemExit('These pieces have no explanation yet (add them in book/pieces.py):\n' + '\n'.join(sorted(f'{a}: {b}' for a, b in missing)))
