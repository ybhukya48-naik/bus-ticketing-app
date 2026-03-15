#!/usr/bin/env python3
import subprocess, sys

proc = subprocess.run(['git','status','--porcelain','-z'], stdout=subprocess.PIPE, check=True)
entries = proc.stdout.split(b'\0')
files = []
for e in entries:
    if not e: continue
    if len(e) <= 3: continue
    files.append(e[3:].decode())

if not files:
    print('No files to commit.')
    sys.exit(0)

failed = []
for f in files:
    print('Committing:', f)
    try:
        subprocess.run(['git','add','--', f], check=True)
        subprocess.run(['git','commit','-m', f'Update: {f}', '--', f], check=True)
    except subprocess.CalledProcessError:
        failed.append(f)

print('Pushing to origin/main...')
try:
    subprocess.run(['git','push','origin','main'], check=True)
    print('Push completed')
except subprocess.CalledProcessError as e:
    print('Push failed:', e)
    sys.exit(1)

if failed:
    print('Failed to commit files:')
    for x in failed:
        print(' -', x)
    sys.exit(2)