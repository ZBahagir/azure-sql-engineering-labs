"""Reproduce the two views from the three CSV files. No third-party dependencies."""
import csv
from pathlib import Path
from statistics import mean, median, stdev

rounds = []
for number, order in enumerate(('ABC', 'BCA', 'CAB'), 1):
    with Path(__file__).with_name(f'round-{number:02}.csv').open() as stream:
        rows = list(csv.DictReader(stream))
    assert ''.join(r['RunMode'] for r in rows) == order
    for r in rows:
        assert r['Result'] == 'PASS' and int(r['OpenTransactions']) == 0
        assert int(r['VerifiedRows']) == 200000 and int(r['InsertStatements']) == 200
        assert int(r['OrderIDSum']) == 20000100000
        assert int(r['Commits']) * int(r['RowsPerCommit']) == 200000
        assert round(200000000 / int(r['ElapsedMs']), 1) == float(r['RowsPerSecond'])
    rounds.append(rows)

stable = [group for group in rounds if all(
    float(r[k+'BeforeMB']) == float(r[k+'AfterMB'])
    for r in group for k in ('Data', 'Log'))]
for label, groups in [('All', rounds), ('Matched stable', stable)]:
    print(label, 'mode n mean_ms median_ms min_ms max_ms sample_sd_ms mean_rows_s net_log_MB')
    for mode in 'ABC':
        rows = [r for group in groups for r in group if r['RunMode'] == mode]
        t = [int(r['ElapsedMs']) for r in rows]
        print(mode, len(t), round(mean(t),1), median(t), min(t), max(t), round(stdev(t),1),
              round(mean(200000000/x for x in t)),
              round(mean(float(r['UsedLogAfterMB'])-float(r['UsedLogBeforeMB']) for r in rows),3))
