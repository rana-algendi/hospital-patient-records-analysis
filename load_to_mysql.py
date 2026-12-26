from getpass import getpass
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

password = getpass('MySQL root password: ')
url = URL.create('mysql+pymysql', username='root', password=password, host='localhost', port=3306)
with create_engine(url).begin() as con:
    con.execute(text('CREATE DATABASE IF NOT EXISTS hospital'))
engine = create_engine(url.set(database='hospital'))

dates = {'patients': ['BIRTHDATE', 'DEATHDATE'], 'encounters': ['START', 'STOP'],
         'procedures': ['START', 'STOP'], 'payers': [], 'organizations': []}
for name, cols in dates.items():
    df = pd.read_csv(Path('clean') / f'{name}.csv', parse_dates=cols)
    df.to_sql(name, engine, if_exists='replace', index=False, chunksize=2000)
    print('loaded', name, len(df))
