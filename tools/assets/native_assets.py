from pathlib import Path
p=Path(__file__).parent
glyphs={
 'scope':'M9 21v-9l3-3h10m20 0h10l3 3v9m0 22v9l-3 3H42m-20 0H12l-3-3v-9 M32 21v9m0 4v9m-11-11h9m4 0h9',
 'overhead':'M32 8 56 24 32 40 8 24Zm-24 26 24 16 24-16M8 44l24 16 24-16',
 'dash':'M15 38h17l-7 14 27-23H35l6-16Zm-7-9h14M12 43h9',
 'shield':'M32 8c10 6 13 8 22 9v11c0 13-8 22-22 29-14-7-22-16-22-29V17c9-1 12-3 22-9Zm-9 24 7 7 12-15',
 'heal':'M32 10a22 22 0 1 1-22 22 22 22 0 0 1 22-22Zm-4 10h8v8h8v8h-8v8h-8v-8h-8v-8h8Z',
 'danger':'M32 9 57 53H7Zm0 14v13m0 8v1',
 'pause':'M21 15v34m22-34v34',
 'extract':'M25 12H12v40h13m-2-20h31M43 21l11 11-11 11',
 'relay':'M32 43v11m-10 0h20m-20-22a14 14 0 0 1 20 0m-27-8a24 24 0 0 1 34 0M8 15a34 34 0 0 1 48 0m-24 25v-1',
 'hostile_robot':'M12 25h40v26H12Zm20 0v-8m-10 20h3m14 0h3M8 40h4m40 0h4',
 'hostile_melee':'M32 9 49 23l-6 20 8 8H13l8-8-6-20Zm-9 21 4 3m14-3-4 3m-12 9h14',
 'hostile_ranged':'M32 8 52 16 56 34 43 51H21L8 34l4-18Zm0 11 10 13-10 13-10-13Z',
 'hostile_rift':'M31 8 50 29l-10 23H25L14 29Zm0 0 4 25-10 19m10-19 15-4m-15 4-21-4',
}
for name,d in glyphs.items():
 (p/f'ui_{name}.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><path d="{d}" fill="none" stroke="#fff" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></svg>')
cards={
 'route':('#ffbc62','M640 248c-32 8-78-37-102-26s-48 60-88 60-64-31-105-31-25 50-80 50','M356 181l37-18 52 13 38-23 76 13m-81 0 22 100m-91-83 26 85m-61-51 14 46m133-80 37 35'),
 'memo':('#62dad2','M560 147v120m-39-80 39-49 38 49m-67-9a40 40 0 0 0 58 0m-75-17a60 60 0 0 0 92 0m-108-19a82 82 0 0 0 124 0','M450 257h216m-183-14h154m-114-109h76'),
 'exit':('#f3e7ce','M523 148h128v137H523Zm-125 70h191m-33-33 33 33-33 33','M566 167h59v100h-59m33-32h9m-178 32h63'),
}
for name,(accent,main,secondary) in cards.items():
 svg=f'''<svg xmlns="http://www.w3.org/2000/svg" width="720" height="360" viewBox="0 0 720 360"><defs><linearGradient id="bg"><stop stop-color="#101722"/><stop offset="1" stop-color="#223445"/></linearGradient><pattern id="grid" width="20" height="20" patternUnits="userSpaceOnUse"><path d="M0 0h20M0 0v20" fill="none" stroke="#fff" opacity=".07"/></pattern></defs><path fill="url(#bg)" d="M0 0h720v360H0z"/><path fill="url(#grid)" d="M392 17h310v326H392z"/><path d="M26 62V24h46m576 0h46v38M26 297v38h46m576 0h46v-38" fill="none" stroke="{accent}" stroke-width="2" opacity=".85"/><path d="M355 220h319M503 77v232m60-232v232m60-232v232" stroke="{accent}" opacity=".16"/><circle cx="562" cy="220" r="84" fill="none" stroke="{accent}" opacity=".35" stroke-dasharray="4 8"/><path d="{secondary}" fill="none" stroke="{accent}" opacity=".40" stroke-width="3" stroke-linecap="round"/><path d="{main}" fill="none" stroke="{accent}" stroke-width="6" stroke-linejoin="round" stroke-linecap="round"/><path d="M31 312h8m5 0h8m5 0h8" stroke="{accent}" stroke-width="3"/></svg>'''
 (p/f'dispatch_{name}.svg').write_text(svg)
