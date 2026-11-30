"""incidents.py [--bias TEXT] <year> <agency>: list the rows in input/ma-<year>.csv for an agency (matches agency name, case-insensitive).
--bias keeps only incidents where some offense's bias contains TEXT (case-insensitive)."""
import csv, sys, os
args = sys.argv[1:]
bias = None
if args[:1] == ['--bias'] and len(args) >= 2:
    bias = args[1].lower()
    args = args[2:]
if len(args) < 2 or not args[0].isdigit():
    sys.exit('usage: incidents.py [--bias TEXT] <year> <agency>')
year = args[0]
name = ' '.join(args[1:]).replace('-', ' ').replace('_', ' ').lower()
root = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../../..'))
rows = list(csv.DictReader(open(os.path.join(root, f'input/ma-{year}.csv'), newline='')))
in_scope = None
if bias:
    in_scope = {r['month_ddocname'] for r in rows if bias in r['incident_offense_biases'].lower()}
seen = set()
for r in rows:
    agency = r['agency_pub_agency_name']
    if name not in agency.lower() and name not in r['agency_ucr_agency_name'].lower():
        continue
    if in_scope is not None and r['month_ddocname'] not in in_scope:
        continue
    key = r['month_ddocname']
    if key in seen:
        continue
    seen.add(key)
    print(' | '.join([agency, key, r['incident_date'], r['incident_offense_names'], r['incident_offense_biases']]))
if not seen:
    sys.exit(f'no rows match {name!r}')
