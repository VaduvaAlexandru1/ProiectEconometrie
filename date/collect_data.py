# -*- coding: utf-8 -*-
"""
Colector de date pentru proiectul de Econometrie 2026-2027 (A1 + A2).

Ruleaza:  python collect_data.py
Produce:
  date/raw/            - descarcarile brute (JSON World Bank, JSON Eurostat, EPU xlsx)
  date/panel_master.csv    - tabel lung: tara x an, toate variabilele disponibile
  date/a1_cross_section.csv - felia transversala pentru A1 (ultimul an complet: 2024)
  date/a2_panel.csv        - panel echilibrat pentru A2 (2015-2024)
  date/DICTIONAR_DATE.md   - documentatia coloanelor (vezi si README-ul proiectului)

Nota: scriptul serveste DOAR la achizitia datelor. Intreaga analiza econometrica
se face in R, pe CSV-urile finale (cerinta oficiala).
"""

import json
import os
import sys

import pandas as pd
import requests

BASE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(BASE, 'raw')
os.makedirs(RAW, exist_ok=True)

YEARS = (2014, 2025)
A1_YEAR = 2024
A2_YEARS = (2015, 2024)

WB_INDICATORS = {
    'CM.MKT.INDX.ZG': 'y_return',      # randament anual indice bursier (% YoY)
    'GOV_WGI_PV.EST': 'pol_stab',      # stabilitate politica (WGI, estimate -2.5..2.5)
    'NY.GDP.MKTP.KD.ZG': 'gdp_growth',  # crestere PIB (%)
    'FP.CPI.TOTL.ZG': 'inflation',     # inflatie CPI (%)
    'SL.UEM.TOTL.NE.ZS': 'unemployment',  # somaj (%)
    'NY.GDP.PCAP.CD': 'gdp_pc',        # PIB/locuitor (USD curenti)
    'FR.INR.LEND': 'lending_rate',     # rata dobanzii la creditare (%)
}

EUROSTAT = {
    'ei_bssi_m_r2': {'params': {'indic': 'BS-ESI-I', 's_adj': 'SA'}, 'name': 'esi'},
    'irt_st_m': {'params': {'int_rt': 'IRT_M3'}, 'name': 'interest_rate_3m'},
}

# Coduri Eurostat (2 litere) -> ISO3
GEO_TO_ISO3 = {
    'AT': 'AUT', 'BE': 'BEL', 'BG': 'BGR', 'HR': 'HRV', 'CY': 'CYP', 'CZ': 'CZE',
    'DK': 'DNK', 'EE': 'EST', 'EL': 'GRC', 'FI': 'FIN', 'FR': 'FRA', 'DE': 'DEU',
    'HU': 'HUN', 'IE': 'IRL', 'IT': 'ITA', 'LT': 'LTU', 'LU': 'LUX', 'MT': 'MLT',
    'NL': 'NLD', 'PL': 'POL', 'PT': 'PRT', 'RO': 'ROU', 'SK': 'SVK', 'SI': 'SVN',
    'ES': 'ESP', 'SE': 'SWE', 'IS': 'ISL', 'NO': 'NOR', 'CH': 'CHE', 'ME': 'MNE',
    'MK': 'MKD', 'RS': 'SRB', 'TR': 'TUR', 'UK': 'GBR', 'BA': 'BIH', 'AL': 'ALB',
}

EPU_NAME_TO_ISO3 = {
    'Australia': 'AUS', 'Brazil': 'BRA', 'Canada': 'CAN', 'Chile': 'CHL',
    'China': 'CHN', 'France': 'FRA', 'Germany': 'DEU', 'Greece': 'GRC',
    'India': 'IND', 'Ireland': 'IRL', 'Italy': 'ITA', 'Japan': 'JPN',
    'Korea': 'KOR', 'Mexico': 'MEX', 'Pakistan': 'PAK', 'Russia': 'RUS',
    'Spain': 'ESP', 'Singapore': 'SGP', 'UK': 'GBR', 'US': 'USA',
}


def log(*a):
    print(*a)


# ---------------------------------------------------------------- World Bank
def wb_countries():
    """Doar tarile reale (fara agregate regionale)."""
    url = 'https://api.worldbank.org/v2/country?format=json&per_page=400'
    j = requests.get(url, timeout=120).json()
    return {c['id']: c['name'] for c in j[1] if c['region']['id'] != 'NA'}


def wb_fetch(code):
    rows, page = [], 1
    while True:
        url = (f'https://api.worldbank.org/v2/country/all/indicator/{code}'
               f'?format=json&per_page=2000&date={YEARS[0]}:{YEARS[1]}&page={page}')
        j = requests.get(url, timeout=120).json()
        meta, data = j[0], j[1] or []
        rows += data
        if page >= (meta.get('pages') or 0):
            break
        page += 1
    return rows


def collect_worldbank(isos):
    frames = []
    for code, var in WB_INDICATORS.items():
        rows = wb_fetch(code)
        fname = os.path.join(RAW, f'wb_{code.replace(".", "_")}.json')
        with open(fname, 'w', encoding='utf-8') as f:
            json.dump(rows, f, ensure_ascii=False)
        df = pd.DataFrame([{
            'country_iso3': r['countryiso3code'],
            'country_name': r['country']['value'],
            'year': int(r['date']),
            'value': r['value'],
        } for r in rows if r['countryiso3code'] in isos])
        df['variable'] = var
        log(f'  WB {code:18s} -> {var:14s} {df["value"].notna().sum():5d} valori | {fname}')
        frames.append(df)
    long = pd.concat(frames)
    return long.pivot_table(index=['country_iso3', 'country_name', 'year'],
                            columns='variable', values='value', aggfunc='first').reset_index()


# ------------------------------------------------------------------ Eurostat
def jsonstat_rows(js):
    ids, sizes = js['id'], js['size']
    inv = {d: {v: k for k, v in js['dimension'][d]['category']['index'].items()} for d in ids}
    rows = []
    for k, v in js['value'].items():
        flat, coord = int(k), {}
        for d in reversed(ids):
            size = sizes[ids.index(d)]
            coord[d] = flat % size
            flat //= size
        row = {d: inv[d][coord[d]] for d in ids}
        row['value'] = v
        rows.append(row)
    return pd.DataFrame(rows)


def collect_eurostat():
    frames = []
    for code, cfg in EUROSTAT.items():
        params = {'format': 'JSON', 'lang': 'EN', 'sinceTimePeriod': f'{YEARS[0]}-01'}
        params.update(cfg['params'])
        r = requests.get(
            f'https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/{code}',
            params=params, timeout=180)
        r.raise_for_status()
        js = r.json()
        fname = os.path.join(RAW, f'eurostat_{code}.json')
        with open(fname, 'w', encoding='utf-8') as f:
            json.dump(js, f, ensure_ascii=False)
        df = jsonstat_rows(js)
        df['country_iso3'] = df['geo'].map(GEO_TO_ISO3)
        df = df.dropna(subset=['country_iso3'])
        df['year'] = df['time'].str[:4].astype(int)
        annual = (df.groupby(['country_iso3', 'year'])['value'].mean()
                    .reset_index().rename(columns={'value': cfg['name']}))
        log(f'  Eurostat {code:14s} -> {cfg["name"]:16s} {annual[cfg["name"]].notna().sum():5d} valori/an-tara | {fname}')
        frames.append(annual)
    out = frames[0]
    for f in frames[1:]:
        out = out.merge(f, on=['country_iso3', 'year'], how='outer')
    return out


# ----------------------------------------------------------------------- EPU
def collect_epu():
    src = os.path.join(RAW, 'epu_all_country_data.xlsx')
    if not os.path.exists(src):
        r = requests.get('https://policyuncertainty.com/media/All_Country_Data.xlsx', timeout=120)
        r.raise_for_status()
        with open(src, 'wb') as f:
            f.write(r.content)
    df = pd.read_excel(src, sheet_name='EPU')
    cols = [c for c in df.columns if c in EPU_NAME_TO_ISO3]
    df = df[['Year', 'Month'] + cols].melt(id_vars=['Year', 'Month'],
                                          var_name='country_name', value_name='epu')
    df['Year'] = pd.to_numeric(df['Year'], errors='coerce')
    df['epu'] = pd.to_numeric(df['epu'], errors='coerce')
    df = df.dropna(subset=['Year'])
    df['country_iso3'] = df['country_name'].map(EPU_NAME_TO_ISO3)
    df['year'] = df['Year'].astype(int)
    df = df.dropna(subset=['epu'])
    annual = df.groupby(['country_iso3', 'year'])['epu'].mean().reset_index()
    log(f'  EPU -> epu {annual["epu"].notna().sum():5d} valori/an-tara (tari: {annual["country_iso3"].nunique()})')
    return annual


# -------------------------------------------------------------------- output
MASTER_COLS = ['country_iso3', 'country_name', 'year', 'y_return', 'pol_stab', 'esi', 'epu',
               'gdp_growth', 'inflation', 'unemployment', 'gdp_pc', 'lending_rate',
               'interest_rate_3m']


def main():
    log('Descarc datele World Bank...')
    isos = wb_countries()
    panel = collect_worldbank(isos)

    log('Descarc datele Eurostat...')
    eu = collect_eurostat()
    panel = panel.merge(eu, on=['country_iso3', 'year'], how='left')

    log('Procesez datele EPU...')
    epu = collect_epu()
    panel = panel.merge(epu, on=['country_iso3', 'year'], how='left')

    panel = panel[MASTER_COLS].sort_values(['country_iso3', 'year']).reset_index(drop=True)
    panel.to_csv(os.path.join(BASE, 'panel_master.csv'), index=False)
    log(f'\npanel_master.csv: {len(panel)} randuri, {panel["country_iso3"].nunique()} tari, ani {panel["year"].min()}-{panel["year"].max()}')

    core = ['y_return', 'pol_stab', 'gdp_growth', 'inflation', 'gdp_pc']
    a1 = panel[(panel['year'] == A1_YEAR) & panel[core].notna().all(axis=1)]
    a1.to_csv(os.path.join(BASE, 'a1_cross_section.csv'), index=False)
    log(f'a1_cross_section.csv ({A1_YEAR}): {len(a1)} tari')

    sub = panel[(panel['year'] >= A2_YEARS[0]) & (panel['year'] <= A2_YEARS[1])]
    complete = sub.groupby('country_iso3')[core].apply(lambda g: g.notna().all().all())
    keep = complete[complete].index
    a2 = sub[sub['country_iso3'].isin(keep)]
    a2.to_csv(os.path.join(BASE, 'a2_panel.csv'), index=False)
    log(f'a2_panel.csv ({A2_YEARS[0]}-{A2_YEARS[1]}): {len(a2)} randuri, {a2["country_iso3"].nunique()} tari, panel echilibrat')


if __name__ == '__main__':
    sys.exit(main())
