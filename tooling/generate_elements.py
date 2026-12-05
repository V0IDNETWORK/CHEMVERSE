#!/usr/bin/env python3
"""Generate CHEMVERSE's reviewed seed element file from the curated CIAAW 2024 table.

CIAAW abridged atomic weights are copied as nominal values plus their published
uncertainties. Elements with no standard atomic weight keep calculation_mass=null;
the representative nuclide mass number is informational only.
"""
from __future__ import annotations
import json
from pathlib import Path

# Z, symbol, English name, CIAAW-2024 abridged nominal value, uncertainty,
# representative mass number (only when no standard atomic weight), Persian name.
ROWS = [
(1,'H','Hydrogen','1.0080','0.0002',None,'هیدروژن'),
(2,'He','Helium','4.0026','0.0001',None,'هلیم'),
(3,'Li','Lithium','6.94','0.06',None,'لیتیم'),
(4,'Be','Beryllium','9.0122','0.0001',None,'بریلیم'),
(5,'B','Boron','10.81','0.02',None,'بور'),
(6,'C','Carbon','12.011','0.002',None,'کربن'),
(7,'N','Nitrogen','14.007','0.001',None,'نیتروژن'),
(8,'O','Oxygen','15.999','0.001',None,'اکسیژن'),
(9,'F','Fluorine','18.998','0.001',None,'فلوئور'),
(10,'Ne','Neon','20.180','0.001',None,'نئون'),
(11,'Na','Sodium','22.990','0.001',None,'سدیم'),
(12,'Mg','Magnesium','24.305','0.002',None,'منیزیم'),
(13,'Al','Aluminium','26.982','0.001',None,'آلومینیم'),
(14,'Si','Silicon','28.085','0.001',None,'سیلیسیم'),
(15,'P','Phosphorus','30.974','0.001',None,'فسفر'),
(16,'S','Sulfur','32.06','0.02',None,'گوگرد'),
(17,'Cl','Chlorine','35.45','0.01',None,'کلر'),
(18,'Ar','Argon','39.95','0.16',None,'آرگون'),
(19,'K','Potassium','39.098','0.001',None,'پتاسیم'),
(20,'Ca','Calcium','40.078','0.004',None,'کلسیم'),
(21,'Sc','Scandium','44.956','0.001',None,'اسکاندیم'),
(22,'Ti','Titanium','47.867','0.001',None,'تیتانیم'),
(23,'V','Vanadium','50.942','0.001',None,'وانادیم'),
(24,'Cr','Chromium','51.996','0.001',None,'کروم'),
(25,'Mn','Manganese','54.938','0.001',None,'منگنز'),
(26,'Fe','Iron','55.845','0.002',None,'آهن'),
(27,'Co','Cobalt','58.933','0.001',None,'کبالت'),
(28,'Ni','Nickel','58.693','0.001',None,'نیکل'),
(29,'Cu','Copper','63.546','0.003',None,'مس'),
(30,'Zn','Zinc','65.38','0.02',None,'روی'),
(31,'Ga','Gallium','69.723','0.001',None,'گالیم'),
(32,'Ge','Germanium','72.630','0.008',None,'ژرمانیم'),
(33,'As','Arsenic','74.922','0.001',None,'آرسنیک'),
(34,'Se','Selenium','78.971','0.008',None,'سلنیم'),
(35,'Br','Bromine','79.904','0.003',None,'برم'),
(36,'Kr','Krypton','83.798','0.002',None,'کریپتون'),
(37,'Rb','Rubidium','85.468','0.001',None,'روبیدیم'),
(38,'Sr','Strontium','87.62','0.01',None,'استرانسیم'),
(39,'Y','Yttrium','88.906','0.001',None,'ایتریم'),
(40,'Zr','Zirconium','91.222','0.003',None,'زیرکونیم'),
(41,'Nb','Niobium','92.906','0.001',None,'نیوبیم'),
(42,'Mo','Molybdenum','95.95','0.01',None,'مولیبدن'),
(43,'Tc','Technetium',None,None,97,'تکنسیم'),
(44,'Ru','Ruthenium','101.07','0.02',None,'روتنیم'),
(45,'Rh','Rhodium','102.91','0.01',None,'رودیم'),
(46,'Pd','Palladium','106.42','0.01',None,'پالادیم'),
(47,'Ag','Silver','107.87','0.01',None,'نقره'),
(48,'Cd','Cadmium','112.41','0.01',None,'کادمیم'),
(49,'In','Indium','114.82','0.01',None,'ایندیم'),
(50,'Sn','Tin','118.71','0.01',None,'قلع'),
(51,'Sb','Antimony','121.76','0.01',None,'آنتیموان'),
(52,'Te','Tellurium','127.60','0.03',None,'تلوریم'),
(53,'I','Iodine','126.90','0.01',None,'ید'),
(54,'Xe','Xenon','131.29','0.01',None,'زنون'),
(55,'Cs','Caesium','132.91','0.01',None,'سزیم'),
(56,'Ba','Barium','137.33','0.01',None,'باریم'),
(57,'La','Lanthanum','138.91','0.01',None,'لانتان'),
(58,'Ce','Cerium','140.12','0.01',None,'سریم'),
(59,'Pr','Praseodymium','140.91','0.01',None,'پرازئودیم'),
(60,'Nd','Neodymium','144.24','0.01',None,'نئودیم'),
(61,'Pm','Promethium',None,None,145,'پرومتیم'),
(62,'Sm','Samarium','150.36','0.02',None,'ساماریم'),
(63,'Eu','Europium','151.96','0.01',None,'یوروپیم'),
(64,'Gd','Gadolinium','157.25','0.01',None,'گادولینیم'),
(65,'Tb','Terbium','158.93','0.01',None,'تربیم'),
(66,'Dy','Dysprosium','162.50','0.01',None,'دیسپروزیم'),
(67,'Ho','Holmium','164.93','0.01',None,'هولمیم'),
(68,'Er','Erbium','167.26','0.01',None,'اربیم'),
(69,'Tm','Thulium','168.93','0.01',None,'تولیم'),
(70,'Yb','Ytterbium','173.05','0.02',None,'ایتربیم'),
(71,'Lu','Lutetium','174.97','0.01',None,'لوتتیم'),
(72,'Hf','Hafnium','178.49','0.01',None,'هافنیم'),
(73,'Ta','Tantalum','180.95','0.01',None,'تانتال'),
(74,'W','Tungsten','183.84','0.01',None,'تنگستن'),
(75,'Re','Rhenium','186.21','0.01',None,'رنیم'),
(76,'Os','Osmium','190.23','0.03',None,'اسمیم'),
(77,'Ir','Iridium','192.22','0.01',None,'ایریدیم'),
(78,'Pt','Platinum','195.08','0.02',None,'پلاتین'),
(79,'Au','Gold','196.97','0.01',None,'طلا'),
(80,'Hg','Mercury','200.59','0.01',None,'جیوه'),
(81,'Tl','Thallium','204.38','0.01',None,'تالیم'),
(82,'Pb','Lead','207.2','1.1',None,'سرب'),
(83,'Bi','Bismuth','208.98','0.01',None,'بیسموت'),
(84,'Po','Polonium',None,None,209,'پولونیم'),
(85,'At','Astatine',None,None,210,'استاتین'),
(86,'Rn','Radon',None,None,222,'رادون'),
(87,'Fr','Francium',None,None,223,'فرانسیم'),
(88,'Ra','Radium',None,None,226,'رادیم'),
(89,'Ac','Actinium',None,None,227,'اکتینیم'),
(90,'Th','Thorium','232.04','0.01',None,'توریم'),
(91,'Pa','Protactinium','231.04','0.01',None,'پروتاکتینیم'),
(92,'U','Uranium','238.03','0.01',None,'اورانیم'),
(93,'Np','Neptunium',None,None,237,'نپتونیم'),
(94,'Pu','Plutonium',None,None,244,'پلوتونیم'),
(95,'Am','Americium',None,None,243,'امریکیم'),
(96,'Cm','Curium',None,None,247,'کوریم'),
(97,'Bk','Berkelium',None,None,247,'برکلیم'),
(98,'Cf','Californium',None,None,251,'کالیفرنیم'),
(99,'Es','Einsteinium',None,None,252,'اینشتینیم'),
(100,'Fm','Fermium',None,None,257,'فرمیم'),
(101,'Md','Mendelevium',None,None,258,'مندلیفیم'),
(102,'No','Nobelium',None,None,259,'نوبلیم'),
(103,'Lr','Lawrencium',None,None,266,'لورنسیم'),
(104,'Rf','Rutherfordium',None,None,267,'رادرفوردیم'),
(105,'Db','Dubnium',None,None,268,'دوبنیم'),
(106,'Sg','Seaborgium',None,None,269,'سیبورگیم'),
(107,'Bh','Bohrium',None,None,270,'بوریم'),
(108,'Hs','Hassium',None,None,277,'هاسیم'),
(109,'Mt','Meitnerium',None,None,278,'مایتنریم'),
(110,'Ds','Darmstadtium',None,None,281,'دارمشتاتیم'),
(111,'Rg','Roentgenium',None,None,282,'رونتگنیم'),
(112,'Cn','Copernicium',None,None,285,'کوپرنیسیم'),
(113,'Nh','Nihonium',None,None,286,'نیهونیم'),
(114,'Fl','Flerovium',None,None,289,'فلروویم'),
(115,'Mc','Moscovium',None,None,290,'موسکوویم'),
(116,'Lv','Livermorium',None,None,293,'لیورموریم'),
(117,'Ts','Tennessine',None,None,294,'تنسین'),
(118,'Og','Oganesson',None,None,294,'اوگانسون'),
]

# Period and group layout. Lanthanoids/actinoids after La/Ac are placed in
# two separate 14-cell rows; group 3 remains represented by La and Ac.
POSITIONS = {}  # Z -> (actual period, group or None, rendered row, rendered column)
for z, g in zip([1,2],[1,18]): POSITIONS[z]=(1,g,1,g)
for period, zs in [(2,range(3,11)),(3,range(11,19))]:
    groups=[1,2,13,14,15,16,17,18]
    for z,g in zip(zs,groups): POSITIONS[z]=(period,g,period,g)
for period,start in [(4,19),(5,37)]:
    for idx,z in enumerate(range(start,start+18),1): POSITIONS[z]=(period,idx,period,idx)
POSITIONS[55]=(6,1,6,1); POSITIONS[56]=(6,2,6,2); POSITIONS[57]=(6,3,6,3)
for z in range(58,72): POSITIONS[z]=(6,None,8,z-54)
for z in range(72,87): POSITIONS[z]=(6,z-68,6,z-68)
POSITIONS[87]=(7,1,7,1); POSITIONS[88]=(7,2,7,2); POSITIONS[89]=(7,3,7,3)
for z in range(90,104): POSITIONS[z]=(7,None,9,z-86)
for z in range(104,119): POSITIONS[z]=(7,z-100,7,z-100)

metalloids={5,14,32,33,51,52,84}
reactive_nonmetals={1,6,7,8,15,16,34}
halogens={9,17,35,53,85,117}
noble_gases={2,10,18,36,54,86,118}
alkali={3,11,19,37,55,87}
alkaline={4,12,20,38,56,88}
post_transition={13,31,49,50,81,82,83,113,114,115,116}

items=[]
for z,symbol,name,mass,uncertainty,mass_number,fa_name in ROWS:
    period,group,table_row,table_column=POSITIONS[z]
    if 57 <= z <= 71: category='Lanthanide'
    elif 89 <= z <= 103: category='Actinide'
    elif z in alkali: category='Alkali metal'
    elif z in alkaline: category='Alkaline earth metal'
    elif z in noble_gases: category='Noble gas'
    elif z in halogens: category='Halogen'
    elif z in metalloids: category='Metalloid'
    elif z in reactive_nonmetals: category='Nonmetal'
    elif z in post_transition: category='Post-transition metal'
    elif (3 <= group <= 12): category='Transition metal'
    else: category='Post-transition metal'
    # In this compact table convention La/Ac occupy group 3 and are d-block
    # by their ground-state outer configurations; the detached series begin
    # at Ce/Th and are represented in the f-block continuation rows.
    block='d' if z in (57, 89) else ('f' if category in ('Lanthanide','Actinide') else ('s' if group in (1,2) or z==2 else ('d' if 3 <= group <= 12 else 'p'))) 
    items.append({
        'atomicNumber': z,
        'symbol': symbol,
        'name': name,
        'nameFa': fa_name,
        'group': group,
        'period': period,
        'tableRow': table_row,
        'tableColumn': table_column,
        'block': block,
        'category': category,
        'standardAtomicWeight': mass,
        'standardAtomicWeightUncertainty': uncertainty,
        'representativeNuclideMassNumber': mass_number,
        'massSource': 'CIAAW Standard Atomic Weights 2024' if mass else None,
        'massSourceUrl': 'https://ciaaw.org/abridged-atomic-weights.htm' if mass else None,
        'massRetrievedAt': '2026-12-05' if mass else None,
        'nuclideNumberSource': 'IUPAC Periodic Table of the Elements' if mass_number else None,
        'nuclideNumberSourceUrl': 'https://iupac.org/what-we-do/periodic-table-of-elements/' if mass_number else None,
        'nuclideNumberEditionDate': '2022-05-04' if mass_number else None,
    })

out=Path(__file__).resolve().parents[1]/'assets'/'data'/'elements.json'
out.write_text(json.dumps({
    'dataset': 'CHEMVERSE element seed dataset',
    'datasetVersion': '1.2.0',
    'updatedAt': '2026-12-05',
    'classificationScheme': 'CHEMVERSE compact 18-group table v1',
    'classificationNote': 'La and Ac occupy group 3 and are assigned to the d block; the detached Ce–Lu and Th–Lr rows are assigned to the f block. Group 3 membership is a documented periodic-table convention, not a universally settled boundary.',
    'sources': [
        {'name':'CIAAW Standard Atomic Weights 2024','url':'https://ciaaw.org/abridged-atomic-weights.htm','retrievedAt':'2026-12-05'},
        {'name':'IUPAC Periodic Table of the Elements','url':'https://iupac.org/what-we-do/periodic-table-of-elements/','editionDate':'2022-05-04'},
    ],
    'elements': items,
}, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
print(f'Wrote {len(items)} elements to {out}')
