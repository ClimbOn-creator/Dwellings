"""Build Pactus' original, fillable learning worksheets (no external material)."""
from pathlib import Path
from shutil import copyfile
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4

ROOT = Path(__file__).resolve().parents[1]
SHEETS = [
 ('buying-criteria', 'Your buying brief', 'DISCOVER / PREPARE',
  'Put your goals into words before exploring an opportunity.', [
   ('Your next chapter', 'What do you want your day-to-day role to look like?'),
   ('Where you fit', 'Which sectors, locations and ways of working suit your experience?'),
   ('Your non-negotiables', 'What must be true for an opportunity to be worth exploring?'),
   ('What is still unknown?', 'List assumptions to check and questions to discuss.'),
   ('One next action', 'What will you do next, with whom, and by when?')]),
 ('due-diligence-questions', 'Questions before decisions', 'EVALUATE / VALIDATE',
  'Separate what you have seen from what still needs an answer.', [
   ('The opportunity', 'Business / opportunity name and the question you are exploring.'),
   ('What you know', 'Record observations, their source and the date you checked them.'),
   ('What to ask', 'What do you need to understand about customers, the team and operations?'),
   ('Evidence and people', 'Which records would help? Who is best placed to explain them?'),
   ('Follow-up', 'Record unanswered questions, the person responsible and a review date.')]),
 ('business-handover', 'A thoughtful handover', 'ACQUIRE / MANAGE AND GROW',
  'Start a conversation about continuity, responsibilities and learning.', [
   ('People and responsibilities', 'Who hands over, who takes over, and who supports the change?'),
   ('Knowledge to transfer', 'List important routines, records and relationships to explain.'),
   ('Learning together', 'What will be demonstrated, practised and checked? With whom?'),
   ('Timing and continuity', 'Name the milestones, responsible people and dates to discuss.'),
   ('The first review', 'What will you check after the handover, and when will you meet?')]),
]

def build(slug, title, stage, intro, sections):
 path = ROOT / 'output/pdf' / f'pactus-{slug}.pdf'
 c = canvas.Canvas(str(path), pagesize=A4)
 c.setTitle(f'Pactus - {title}'); c.setAuthor('Pactus')
 w,h = A4; ink=HexColor('#102531'); blue=HexColor('#0089A4')
 c.setFillColor(HexColor('#E5F4F1')); c.rect(0,h-180,w,180,fill=1,stroke=0)
 c.setFillColor(ink); c.setFont('Helvetica-Bold',22); c.drawString(44,h-48,'PACTUS')
 c.setFillColor(blue); c.setFont('Helvetica-Bold',9); c.drawString(44,h-73,stage)
 c.setFillColor(ink); c.setFont('Helvetica-Bold',26); c.drawString(44,h-112,title)
 c.setFont('Helvetica',11); c.drawString(44,h-139,intro)
 c.setFont('Helvetica',9); c.drawString(44,h-158,'Type into the fields, save your own copy, or print and write by hand.')
 y=h-211
 for index,(heading,prompt) in enumerate(sections):
  c.setFillColor(ink); c.setFont('Helvetica-Bold',12); c.drawString(44,y,f'0{index+1}  {heading}')
  c.setFont('Helvetica',9); c.drawString(44,y-17,prompt)
  c.acroForm.textfield(name=f'{slug}-{index}', tooltip=prompt,
   x=44,y=y-83,width=w-88,height=56,fieldFlags='multiline',
   fontName='Helvetica',fontSize=11,textColor=ink,
   fillColor=HexColor('#FAFCFC'),borderColor=HexColor('#C1D3D7'),
   borderWidth=.7,forceBorder=True)
  y-=113
 c.setFillColor(ink); c.setFont('Helvetica',8)
 c.drawString(44,34,'Keep your completed worksheet private. Nothing you type is sent to Pactus.')
 c.drawRightString(w-44,34,'PACTUS / LEARNING WORKSHEET / 1')
 c.showPage(); c.save()
 copyfile(path,ROOT/'web/worksheets'/path.name)
 print(path)

if __name__ == '__main__':
 for row in SHEETS: build(*row)
