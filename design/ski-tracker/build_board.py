#!/usr/bin/env python3
"""Generate a routed, unverified radio-carrier draft, its netlist and previews.

Uses only the standard library. Optional --png needs Pillow. Does not replace
an EDA parser, ERC/DRC, zone fill, footprint review or hardware validation.
"""
import argparse
import csv
import html
import json
import math
from pathlib import Path
from xml.etree.ElementTree import Element, SubElement, ElementTree

ROOT = Path(__file__).resolve().parent
OUT = ROOT / 'routed-draft'
LAYERS = ['F.Cu', 'In1.Cu', 'In2.Cu', 'B.Cu']
NETS = {'': 0, 'GND': 1, '+3V3_REG': 2, 'SWDCLK': 3, 'SWDIO': 4,
        'nRESET': 5, 'LED_GPIO': 6, 'LED_A': 7}
parts, pads, tracks, vias = [], [], [], []
GROUND_Y = 13.35


def add_part(ref, value, name, x, y, description):
    part = dict(ref=ref, value=value, footprint=name, x=x, y=y,
                description=description, pads=[])
    parts.append(part)
    return part


def add_pad(part, number, x, y, w, h, net='', kind='smd', drill=0):
    p = dict(ref=part['ref'], number=str(number), x=x, y=y, w=w, h=h,
             net=net, kind=kind, drill=drill)
    part['pads'].append(p)
    pads.append(p)
    return p


def route(net, layer, width, *points):
    for a, b in zip(points, points[1:]):
        if a != b:
            tracks.append(dict(net=net, layer=layer, width=width, a=a, b=b))


def via(net, x, y):
    vias.append(dict(net=net, x=x, y=y, diameter=.6, drill=.3))


def create_design():
    module = add_part('U1', 'DWM3001C', 'SkiTracker:DWM3001C_QorvoGeometry',
                      7.5, 31, 'BLE/UWB/MCU/accelerometer integrated module')
    pins = {1:'GND', 2:'SWDCLK', 3:'SWDIO', 11:'GND', 12:'+3V3_REG',
            21:'GND', 24:'LED_GPIO', 38:'GND', 47:'nRESET', 48:'GND'}
    source = json.loads((ROOT / 'module-pad-geometry.json').read_text())
    assert {int(p['number']) for p in source} == set(range(1, 49))
    for p in sorted(source, key=lambda p: int(p['number'])):
        w, h = p['w_mm'], p['h_mm']
        assert p['shape'] == 2 and p['layer'] == 1
        if abs(p['rotation'] - 90) < .001:
            w, h = h, w
        else:
            assert abs(p['rotation']) < .001
        add_pad(module, p['number'], round(7.5+p['x_mm'], 3),
                round(31+p['y_mm'], 3), round(w, 3), round(h, 3),
                pins.get(int(p['number']), ''))

    # Bare wire/pogo interfaces intentionally avoid an unselected connector body.
    j1 = add_part('J1', 'REGULATED_3V3_INPUT', 'SkiTracker:WirePads_2.54mm',
                  10, 38, 'Two plated wire holes; external regulated pack only')
    add_pad(j1, 1, 10, 38, 2.2, 2.2, '+3V3_REG', 'thru_hole', 1.0)
    add_pad(j1, 2, 12.54, 38, 2.2, 2.2, 'GND', 'thru_hole', 1.0)
    j2 = add_part('J2', 'SWD_CUSTOM_1X5', 'SkiTracker:SWD_WirePads_2mm',
                  2.5, 15, 'Custom pinout; not a standard ARM/SWD cable connector')
    for i, net in enumerate(['GND','SWDCLK','SWDIO','+3V3_REG','nRESET']):
        add_pad(j2, i+1, 2.5, 15+i*2, 1.3, 1.3, net, 'thru_hole', .7)
    c1 = add_part('C1', '100nF_X7R_10V', 'SkiTracker:C_0603', 5, 25.65,
                  'Nominal 0603 decoupling land pattern; MPN not selected')
    add_pad(c1, 1, 5, 24.85, 1, 1, '+3V3_REG')
    add_pad(c1, 2, 5, 26.45, 1, 1, 'GND')
    c2 = add_part('C2', '10uF_X7R_10V', 'SkiTracker:C_0805', 3.5, 29.4,
                  'Nominal 0805 bulk capacitor; effective capacitance to review')
    add_pad(c2, 1, 3.5, 28.5, 1.2, 1.4, '+3V3_REG')
    add_pad(c2, 2, 3.5, 30.3, 1.2, 1.4, 'GND')
    r1 = add_part('R1', '1k_1pct', 'SkiTracker:R_0603', 16.5, 34.6,
                  'Nominal 0603 resistor; limits optional status LED current')
    add_pad(r1, 1, 16.5, 33.8, 1, 1, 'LED_GPIO')
    add_pad(r1, 2, 16.5, 35.4, 1, 1, 'LED_A')
    d1 = add_part('D1', 'GREEN_LED_0603', 'SkiTracker:LED_0603', 16.5, 38,
                  'Nominal 0603 LED; polarity/MPN require review')
    add_pad(d1, 1, 16.5, 38.8, 1, 1, 'GND')  # cathode
    add_pad(d1, 2, 16.5, 37.2, 1, 1, 'LED_A')  # anode

    route('+3V3_REG', 'F.Cu', .5, (10,38), (6.2,38), (1.2,33),
          (1.2,24.85), (5,24.85), (7.66,24.85))
    route('+3V3_REG', 'F.Cu', .5, (1.2,28.5), (3.5,28.5))
    route('+3V3_REG', 'F.Cu', .3, (2.5,21), (1.2,22.3), (1.2,24.85))
    route('SWDCLK', 'F.Cu', .2, (7.66,14.85), (5.3,14.85),
          (4.6,15.55), (4.6,17), (2.5,17))
    route('SWDIO', 'F.Cu', .2, (7.66,15.85), (5.8,15.85),
          (5.3,16.35), (5.3,18.3), (4.6,19), (2.5,19))
    route('nRESET', 'F.Cu', .2, (26.47,14.85), (30.2,14.85))
    via('nRESET', 30.2,14.85)
    route('nRESET', 'B.Cu', .2, (30.2,14.85), (30.2,33.3),
          (29.2,34.3), (3.5,34.3), (2.5,33.3), (2.5,23))
    route('LED_GPIO', 'F.Cu', .2, (16.5,30.84), (16.5,33.8))
    route('LED_A', 'F.Cu', .2, (16.5,35.4), (16.5,37.2))
    for a, b in [((7.66,13.85),(5.6,13.85)),
                 ((7.66,23.85),(5.3,23.85)),
                 ((13.5,30.84),(13.5,33)),
                 ((26.47,23.85),(28.5,23.85)),
                 ((26.47,13.85),(28.5,13.85)),
                 ((5,26.45),(5.8,26.45)),
                 ((3.5,30.3),(4.3,30.3)),
                 ((16.5,38.8),(16.5,40))]:
        route('GND', 'F.Cu', .25, a, b)
        via('GND', *b)
    for x,y in [(32,16),(32,21),(32,27),(32,32),(32,40),
                (7.5,35),(21,40),(26,40)]:
        via('GND',x,y)


def q(s):
    return json.dumps(str(s))


def fp_string(p):
    x,y=p['x'],p['y']
    s=[f'  (footprint {q(p["footprint"])} (layer "F.Cu") (at {x} {y})',
       f'    (attr {"smd" if all(a["kind"]=="smd" for a in p["pads"]) else "through_hole"})',
       f'    (fp_text reference {q(p["ref"])} (at 0 0) (layer "F.Fab") (effects (font (size .8 .8) (thickness .12))))',
       f'    (fp_text value {q(p["value"])} (at 0 1.3) (layer "F.Fab") hide (effects (font (size .7 .7) (thickness .1))))']
    if p['ref']=='U1':
        s.append('    (fp_rect (start 0 -27.1) (end 19.13 0) (stroke (width .1) (type default)) (fill none) (layer "F.Fab"))')
        s.append('    (fp_rect (start 0 -27.1) (end 19.13 -17.77) (stroke (width .15) (type default)) (fill none) (layer "Dwgs.User"))')
    for a in p['pads']:
        layers='"*.Cu" "*.Mask"' if a['kind']=='thru_hole' else '"F.Cu" "F.Paste" "F.Mask"'
        shape='circle' if a['kind']=='thru_hole' else 'rect'
        drill=f'(drill {a["drill"]})' if a['drill'] else ''
        net=f'(net {NETS[a["net"]]} {q(a["net"])})' if a['net'] else ''
        s.append(f'    (pad {q(a["number"])} {a["kind"]} {shape} (at {a["x"]-x:.3f} {a["y"]-y:.3f}) (size {a["w"]} {a["h"]}) {drill} (layers {layers}) {net})')
    s.append('  )')
    return '\n'.join(s)


def write_board():
    s=['(kicad_pcb (version 20221018) (generator pcbnew)',
       '  (general (thickness 1.6))', '  (paper "A4")',
       '  (layers (0 "F.Cu" signal) (1 "In1.Cu" power) (2 "In2.Cu" power) (31 "B.Cu" signal)',
       '    (36 "B.SilkS" user "b.silkscreen") (37 "F.SilkS" user "f.silkscreen")',
       '    (34 "B.Paste" user) (35 "F.Paste" user) (38 "B.Mask" user) (39 "F.Mask" user)',
       '    (40 "Dwgs.User" user "user.drawings") (44 "Edge.Cuts" user)',
       '    (48 "B.Fab" user) (49 "F.Fab" user))',
       '  (setup (pad_to_mask_clearance .05))']
    for net,num in NETS.items():
        s.append(f'  (net {num} {q(net)})')
    for p in parts:s.append(fp_string(p))
    for a,b in [((0,0),(34,0)),((34,0),(34,43)),((34,43),(0,43)),((0,43),(0,0))]:
        s.append(f'  (gr_line (start {a[0]} {a[1]}) (end {b[0]} {b[1]}) (stroke (width .05) (type default)) (layer "Edge.Cuts"))')
    for text,x,y,size in [('ANTENNA / NO COPPER',17,2,.8),
                           ('3V3 REG ONLY',9,41,.7),('DRAFT A',26,41,.7)]:
        s.append(f'  (gr_text {q(text)} (at {x} {y}) (layer "F.SilkS") (effects (font (size {size} {size}) (thickness .12))))')
    for t in tracks:
        a,b=t['a'],t['b']
        s.append(f'  (segment (start {a[0]} {a[1]}) (end {b[0]} {b[1]}) (width {t["width"]}) (layer {q(t["layer"])}) (net {NETS[t["net"]]}))')
    for v in vias:
        s.append(f'  (via (at {v["x"]} {v["y"]}) (size .6) (drill .3) (layers "F.Cu" "B.Cu") (net {NETS[v["net"]]}))')
    for layer in LAYERS:
        s.append(f'''  (zone (net 1) (net_name "GND") (layer {q(layer)}) (hatch edge .5)
    (connect_pads yes (clearance .2)) (min_thickness .2)
    (fill yes (thermal_gap .2) (thermal_bridge_width .25))
    (polygon (pts (xy .5 {GROUND_Y}) (xy 33.5 {GROUND_Y}) (xy 33.5 42.5) (xy .5 42.5))))''')
    s.append(f'''  (zone (net 0) (net_name "") (layers "F.Cu" "In1.Cu" "In2.Cu" "B.Cu") (hatch edge .5)
    (keepout (tracks not_allowed) (vias not_allowed) (pads not_allowed) (copperpour not_allowed) (footprints allowed))
    (polygon (pts (xy 0 0) (xy 34 0) (xy 34 {GROUND_Y}) (xy 0 {GROUND_Y}))))''')
    s.append(')')
    (OUT/'ski_tracker_revA.kicad_pcb').write_text('\n'.join(s)+'\n')


def write_netlist():
    root=Element('export',version='D')
    design=SubElement(root,'design')
    SubElement(design,'source').text='design.json (programmatic draft; no native schematic)'
    comps=SubElement(root,'components')
    for p in parts:
        c=SubElement(comps,'comp',ref=p['ref'])
        SubElement(c,'value').text=p['value']
        SubElement(c,'footprint').text=p['footprint']
        SubElement(c,'description').text=p['description']
    ns=SubElement(root,'nets')
    for name,num in NETS.items():
        if not name:continue
        n=SubElement(ns,'net',code=str(num),name=name)
        for p in pads:
            if p['net']==name:SubElement(n,'node',ref=p['ref'],pin=p['number'])
    ElementTree(root).write(OUT/'connectivity.xml',encoding='utf-8',xml_declaration=True)
    with (OUT/'BOM.csv').open('w',newline='') as f:
        w=csv.writer(f);w.writerow(['Reference','Value / requirement','Footprint','Selection status'])
        for p in parts:
            w.writerow([p['ref'],p['value'],p['footprint'],
                        'Candidate module; firmware support to verify' if p['ref']=='U1' else p['description']])


# Independent geometric checks on explicit copper only. NOT a CAD DRC engine.
def point_segment(p,a,b):
    dx,dy=b[0]-a[0],b[1]-a[1]
    t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/(dx*dx+dy*dy))) if dx or dy else 0
    return math.hypot(p[0]-a[0]-t*dx,p[1]-a[1]-t*dy)


def orient(a,b,c):return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])


def segments_distance(a,b,c,d):
    o1,o2,o3,o4=orient(a,b,c),orient(a,b,d),orient(c,d,a),orient(c,d,b)
    if o1*o2<0 and o3*o4<0:return 0
    return min(point_segment(a,c,d),point_segment(b,c,d),point_segment(c,a,b),point_segment(d,a,b))


def rect_edges(p):
    x,y,w,h=p['x'],p['y'],p['w']/2,p['h']/2
    ps=[(x-w,y-h),(x+w,y-h),(x+w,y+h),(x-w,y+h)]
    return list(zip(ps,ps[1:]+ps[:1]))


def segment_rect(a,b,p):
    for x,y in [a,b]:
        if abs(x-p['x'])<=p['w']/2 and abs(y-p['y'])<=p['h']/2:return 0
    return min(segments_distance(a,b,c,d) for c,d in rect_edges(p))


def check_geometry():
    failures=[]; clearance=.2; eps=1e-5
    for i,t in enumerate(tracks):
        for p in pads:
            if p['net']==t['net'] or (p['kind']=='smd' and t['layer']!='F.Cu'):continue
            distance=(point_segment((p['x'],p['y']),t['a'],t['b'])-p['w']/2
                      if p['kind']=='thru_hole' else segment_rect(t['a'],t['b'],p))
            if distance-t['width']/2<clearance-eps:
                failures.append(f'track {i} {t["net"]} vs pad {p["ref"]}.{p["number"]}')
        for j,u in enumerate(tracks[:i]):
            if t['net']==u['net'] or t['layer']!=u['layer']:continue
            if segments_distance(t['a'],t['b'],u['a'],u['b'])-(t['width']+u['width'])/2<clearance-eps:
                failures.append(f'tracks {i}/{j}: {t["net"]}/{u["net"]}')
        for v in vias:
            if v['net']==t['net']:continue
            if point_segment((v['x'],v['y']),t['a'],t['b'])-(v['diameter']+t['width'])/2<clearance-eps:
                failures.append(f'track {i} vs via {v["net"]} {v["x"]},{v["y"]}')
    for v in vias:
        for p in pads:
            if v['net']==p['net']:continue
            dx=max(abs(v['x']-p['x'])-p['w']/2,0)
            dy=max(abs(v['y']-p['y'])-p['h']/2,0)
            distance=(math.hypot(v['x']-p['x'],v['y']-p['y'])-p['w']/2
                      if p['kind']=='thru_hole' else math.hypot(dx,dy))
            if distance-v['diameter']/2<clearance-eps:
                failures.append(f'via {v["x"]},{v["y"]} vs {p["ref"]}.{p["number"]}')
    for i,v in enumerate(vias):
        for u in vias[:i]:
            if v['net']==u['net']:continue
            if math.hypot(v['x']-u['x'],v['y']-u['y'])-(v['diameter']+u['diameter'])/2<clearance-eps:
                failures.append('Different-net vias too close')
    for i,p in enumerate(pads):
        for u in pads[:i]:
            if p['net'] and p['net']==u['net']:continue
            if p['kind']=='thru_hole' and u['kind']=='thru_hole':
                distance=math.hypot(p['x']-u['x'],p['y']-u['y'])-(p['w']+u['w'])/2
            elif p['kind']=='smd' and u['kind']=='smd':
                dx=max(abs(p['x']-u['x'])-(p['w']+u['w'])/2,0)
                dy=max(abs(p['y']-u['y'])-(p['h']+u['h'])/2,0)
                distance=math.hypot(dx,dy)
            else:
                c,r=(p,u) if p['kind']=='thru_hole' else (u,p)
                dx=max(abs(c['x']-r['x'])-r['w']/2,0)
                dy=max(abs(c['y']-r['y'])-r['h']/2,0)
                distance=math.hypot(dx,dy)-c['w']/2
            if distance<clearance-eps:
                failures.append(f'pads {p["ref"]}.{p["number"]}/{u["ref"]}.{u["number"]}')
    # Copper must stay below antenna exclusion and inside the edge margin.
    for p in pads:
        if p['y']-p['h']/2<GROUND_Y:failures.append('pad in antenna keepout')
        if min(p['x']-p['w']/2,34-p['x']-p['w']/2,
               p['y']-p['h']/2,43-p['y']-p['h']/2)<.5-eps:
            failures.append('pad too close to board edge')
    for t in tracks:
        for x,y in [t['a'],t['b']]:
            r=t['width']/2
            if min(x-r-.5,34-x-r-.5,y-r-GROUND_Y,43-y-r-.5)<.0:failures.append('trace outside routing region')
    for v in vias:
        if v['y']-.3<GROUND_Y:failures.append('via in antenna keepout')
    return sorted(set(failures))


def check_connectivity():
    # Exact graph of track endpoints, TH pads, vias and intentional T-junctions.
    # Ground nodes join through the intended internal zones, assumed filled.
    failures=[]
    def key(x,y,layer):return(round(x,4),round(y,4),layer)
    for net in NETS:
        if not net:continue
        nodes={}; graph={}
        def node(x,y,layer):
            k=key(x,y,layer);graph.setdefault(k,set());return k
        def link(a,b):graph[a].add(b);graph[b].add(a)
        for p in pads:
            if p['net']!=net:continue
            ls=LAYERS if p['kind']=='thru_hole' else ['F.Cu']
            ns=[node(p['x'],p['y'],l) for l in ls];nodes[f'{p["ref"]}.{p["number"]}']=ns[0]
            for a,b in zip(ns,ns[1:]):link(a,b)
        for v in vias:
            if v['net']!=net:continue
            ns=[node(v['x'],v['y'],l) for l in LAYERS]
            for a,b in zip(ns,ns[1:]):link(a,b)
        for t in tracks:
            if t['net']!=net:continue
            link(node(*t['a'],t['layer']),node(*t['b'],t['layer']))
        for t in tracks:
            if t['net']!=net:continue
            ns=[k for k in graph if k[2]==t['layer'] and point_segment(k[:2],t['a'],t['b'])<1e-5]
            for k in ns:link(k,key(*t['a'],t['layer']))
        if net=='GND':
            plane=[k for k in graph if k[2] in ['In1.Cu','In2.Cu']]
            for a,b in zip(plane,plane[1:]):link(a,b)
        if nodes:
            seen=set();stack=[next(iter(nodes.values()))]
            while stack:
                k=stack.pop()
                if k in seen:continue
                seen.add(k);stack.extend(graph[k]-seen)
            failures += [f'{net}: disconnected {name}' for name,k in nodes.items() if k not in seen]
    return failures


def svg_layer(layer):
    scale=14;ox=60;oy=100
    def X(x):return ox+scale*x
    def Y(y):return oy+scale*y
    color={'F.Cu':'#ff7272','In1.Cu':'#8fc9ff','In2.Cu':'#c5a5ff','B.Cu':'#78dcf0'}[layer]
    s=[f'<svg xmlns="http://www.w3.org/2000/svg" width="650" height="800" viewBox="0 0 650 800">',
       '<rect width="650" height="800" fill="#101b29"/>',
       f'<text x="60" y="45" fill="white" font-family="Arial" font-size="23">{layer} / ROUTED DRAFT A</text>',
       '<text x="60" y="73" fill="#b7cadd" font-family="Arial" font-size="14">34 × 43 mm carrier · top-view coordinates on every layer</text>',
       f'<rect x="{X(0)}" y="{Y(0)}" width="{34*scale}" height="{43*scale}" fill="#14392f" stroke="#d2e4d9" stroke-width="2"/>',
       f'<rect x="{X(.5)}" y="{Y(GROUND_Y)}" width="{33*scale}" height="{(42.5-GROUND_Y)*scale}" fill="{color}" opacity=".16"/>',
       f'<text x="{X(2)}" y="{Y(5)}" fill="#ffe1a1" font-family="Arial" font-size="15">ANTENNA / ALL-LAYER KEEPOUT</text>',
       f'<line x1="{X(0)}" y1="{Y(GROUND_Y)}" x2="{X(34)}" y2="{Y(GROUND_Y)}" stroke="#ffe1a1" stroke-dasharray="6 5"/>',
       f'<rect x="{X(7.5)}" y="{Y(3.9)}" width="{19.13*scale}" height="{27.1*scale}" fill="none" stroke="#d1e4d5" stroke-dasharray="5 5"/>']
    if layer in ['F.Cu','B.Cu']:
        for t in tracks:
            if t['layer']!=layer:continue
            c='#ffbd69' if t['net']=='+3V3_REG' else '#8ae0ba' if t['net']=='GND' else color
            s.append(f'<line x1="{X(t["a"][0])}" y1="{Y(t["a"][1])}" x2="{X(t["b"][0])}" y2="{Y(t["b"][1])}" stroke="{c}" stroke-width="{t["width"]*scale}" stroke-linecap="round"/>')
    for p in pads:
        if p['kind']=='smd' and layer!='F.Cu':continue
        if p['kind']=='thru_hole':
            s.append(f'<circle cx="{X(p["x"])}" cy="{Y(p["y"])}" r="{p["w"]*scale/2}" fill="#f2ca75"/><circle cx="{X(p["x"])}" cy="{Y(p["y"])}" r="{p["drill"]*scale/2}" fill="#101b29"/>')
        else:
            s.append(f'<rect x="{X(p["x"]-p["w"]/2)}" y="{Y(p["y"]-p["h"]/2)}" width="{p["w"]*scale}" height="{p["h"]*scale}" fill="#f2ca75"/>')
    for v in vias:
        s.append(f'<circle cx="{X(v["x"])}" cy="{Y(v["y"])}" r="{.3*scale}" fill="{color}"/><circle cx="{X(v["x"])}" cy="{Y(v["y"])}" r="{.15*scale}" fill="#101b29"/>')
    for text,x,y in [('U1 DWM3001C',11,22),('C1',6.4,26.7),('C2',5,30.4),('J1 + / −',8.8,41),('J2 SWD',.4,12.5),('R1',18.2,34.8),('D1',18.2,38.5)]:
        s.append(f'<text x="{X(x)}" y="{Y(y)}" fill="#e8f0fa" font-family="Arial" font-size="12">{html.escape(text)}</text>')
    s += ['<text x="60" y="734" fill="#b7cadd" font-family="Arial" font-size="13">Faint ground area = unfilled zone intent; actual clearances need CAD refill.</text>',
          '<text x="60" y="760" fill="#ffd18a" font-family="Arial" font-size="14">UNVERIFIED · DO NOT FABRICATE · REGULATED 3.3 V INPUT ONLY</text>','</svg>']
    return '\n'.join(s)


def png_overview():
    from PIL import Image,ImageDraw,ImageFont
    im=Image.new('RGB',(1500,1060),'#101b29');d=ImageDraw.Draw(im)
    font='/System/Library/Fonts/Supplemental/Arial.ttf'
    f=ImageFont.truetype(font,19);small=ImageFont.truetype(font,15);title=ImageFont.truetype(font,30)
    d.text((40,25),'SKI TRACKER — FOUR COPPER LAYERS / ROUTED DRAFT A',font=title,fill='white')
    d.text((40,70),'34 × 43 mm carrier • regulated 3.3 V pack input • not fabrication-ready',font=f,fill='#b7cadd')
    scale=8.8
    colors=['#ff7272','#8fc9ff','#c5a5ff','#78dcf0']
    for i,layer in enumerate(LAYERS):
        ox=40+i*370;oy=160
        X=lambda x:ox+x*scale
        Y=lambda y:oy+y*scale
        d.text((ox,120),f'L{i+1}: {layer}',font=f,fill=colors[i])
        d.rectangle((X(0),Y(0),X(34),Y(43)),fill='#14392f',outline='#d2e4d9',width=2)
        d.rectangle((X(.5),Y(GROUND_Y),X(33.5),Y(42.5)),fill=['#413833','#2a4655','#3d3a56','#244b50'][i])
        d.text((X(1),Y(2)), 'ANTENNA',font=small,fill='#ffe1a1')
        d.text((X(1),Y(4.2)), 'NO COPPER',font=small,fill='#ffe1a1')
        d.line((X(0),Y(GROUND_Y),X(34),Y(GROUND_Y)),fill='#ffe1a1',width=1)
        d.rectangle((X(7.5),Y(3.9),X(26.63),Y(31)),outline='#a6c8bd',width=1)
        for t in tracks:
            if t['layer']!=layer:continue
            color='#ffbd69' if t['net']=='+3V3_REG' else '#8ae0ba' if t['net']=='GND' else colors[i]
            d.line((X(t['a'][0]),Y(t['a'][1]),X(t['b'][0]),Y(t['b'][1])),fill=color,width=max(2,round(t['width']*scale)))
        for p in pads:
            if p['kind']=='smd' and layer!='F.Cu':continue
            box=(X(p['x']-p['w']/2),Y(p['y']-p['h']/2),X(p['x']+p['w']/2),Y(p['y']+p['h']/2))
            (d.ellipse if p['kind']=='thru_hole' else d.rectangle)(box,fill='#f2ca75')
            if p['drill']:
                r=p['drill']/2;d.ellipse((X(p['x']-r),Y(p['y']-r),X(p['x']+r),Y(p['y']+r)),fill='#101b29')
        for v in vias:
            x,y=v['x'],v['y'];d.ellipse((X(x-.3),Y(y-.3),X(x+.3),Y(y+.3)),fill=colors[i]);d.ellipse((X(x-.15),Y(y-.15),X(x+.15),Y(y+.15)),fill='#101b29')
        label=['Power + signals','Ground zone','Ground zone','Reset + ground zone'][i]
        d.text((ox,560),label,font=small,fill='#eaf3fc')
        d.text((ox,587),'All shown from top',font=small,fill='#b7cadd')
    text=[
        'ROUTING: 0.50 mm main power / 0.30 mm debug reference / 0.20 mm signals',
        'VIAS: 0.60 mm diameter / 0.30 mm drill • preliminary 0.20 mm copper clearance',
        'U1 includes BLE, UWB, MCU and accelerometer. R1 + D1 provide an optional status light.',
        'J1: regulated 3.3 V input. J2: custom SWD service pinout. Battery regulator / charger not included.',
        'Antenna clearance must extend into the enclosure; nearby binding metal still requires RF testing.',
        'Ground shading shows intended zones, not a CAD-calculated copper fill.',
        'No native Altium/KiCad DRC, import test, RF test or hardware test has been performed.',
        'DO NOT FABRICATE: first review the netlist, footprints, pack interface and antenna integration.'
    ]
    for j,t in enumerate(text):d.text((40,655+j*43),t,font=f,fill='#ffd18a' if j==len(text)-1 else '#c2d3e4')
    im.save(OUT/'layers-overview.png')


def main():
    args=argparse.ArgumentParser();args.add_argument('--png',action='store_true');opts=args.parse_args()
    OUT.mkdir(exist_ok=True)
    create_design()
    failures=check_geometry()+check_connectivity()
    report={'scope':'Custom checks of explicit copper geometry and connectivity; not EDA DRC',
            'clearance_mm':.2,'module_pads':48,'total_pads':len(pads),
            'segments':len(tracks),'vias':len(vias),'failures':failures,
            'ground_connectivity':'Assumes filled intended internal GND zones',
            'unperformed':['Native EDA parsing','Altium import','Zone refill','CAD DRC/ERC',
                           'Fabricator stackup review','Hardware and RF tests']}
    (OUT/'validation.json').write_text(json.dumps(report,indent=2)+'\n')
    if failures:
        raise SystemExit('\n'.join(failures))
    write_board();write_netlist()
    (OUT/'design.json').write_text(json.dumps(dict(board_mm=[34,43],layers=LAYERS,
        parts=parts,tracks=tracks,vias=vias,antenna_keepout_y_max_mm=GROUND_Y),indent=2)+'\n')
    for i,layer in enumerate(LAYERS):
        (OUT/f'L{i+1}-{layer}.svg').write_text(svg_layer(layer))
    if opts.png:png_overview()
    print(json.dumps(report,indent=2))


if __name__=='__main__':main()
