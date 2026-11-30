"""incidents.py <year> <agency>: list the rows in input/ma-<year>.csv for an agency (matches agency name, case-insensitive)."""
import csv, sys, os
if len(sys.argv) < 3 or not sys.argv[1].isdigit():
    sys.exit('usage: incidents.py <year> <agency>')
year = sys.argv[1]
name = ' '.join(sys.argv[2:]).replace('-', ' ').replace('_', ' ').lower()
root = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../../..'))
seen = set()
for r in csv.DictReader(open(os.path.join(root, f'input/ma-{year}.csv'), newline='')):
    agency = r['agency_pub_agency_name']
    if name not in agency.lower() and name not in r['agency_ucr_agency_name'].lower():
        continue
    key = r['month_ddocname']
    if key in seen:
        continue
    seen.add(key)
    print(' | '.join([agency, key, r['incident_date'], r['incident_offense_names'], r['incident_offense_biases']]))
if not seen:
    sys.exit(f'no rows match {name!r}')
