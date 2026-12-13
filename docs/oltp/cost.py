"""Compare compute costs for a repeating 24-hour profile with idle pause disabled."""
import argparse
import csv
from decimal import Decimal as D
from pathlib import Path

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--profile', type=Path, default=Path(__file__).with_name('day.csv'))
p.add_argument('--days', type=int, default=30)
p.add_argument('--cores', type=int, default=8, help='Provisioned size and serverless ceiling')
p.add_argument('--minimum', type=D, default=D('1'), help='Online billable floor')
p.add_argument('--provisioned', type=D, default=D('0.25'), help='EUR per vCore-hour')
p.add_argument('--serverless', type=D, default=D('0.40'), help='EUR per vCore-hour')
a = p.parse_args()
if min(a.days, a.cores, a.minimum, a.provisioned, a.serverless) <= 0:
    p.error('All parameters must be positive')
hours = usage = D(0)
with a.profile.open(encoding='utf-8-sig', newline='') as f:
    for row in csv.DictReader(f):
        h, v = D(row['hours']), D(row['billable_vcores'])
        if h <= 0 or not a.minimum <= v <= a.cores:
            p.error('Check hours and billable vCores for ' + row['period'])
        hours += h
        usage += h * v
if hours != 24:
    p.error('Profile must total 24 hours')
fixed = hours * a.cores * a.days * a.provisioned
variable = usage * a.days * a.serverless
print(f'Daily serverless vCore-hours {usage}, provisioned {hours*a.cores}')
print(f'Average billable vCores {usage/hours:.3f}, break-even {a.cores*a.provisioned/a.serverless:.3f}')
print(f'{a.days} days, compute only (EUR): provisioned {fixed:.2f}, serverless {variable:.2f}')
print(f'Serverless savings (EUR) {fixed-variable:.2f} ({(fixed-variable)/fixed:.2%})')
