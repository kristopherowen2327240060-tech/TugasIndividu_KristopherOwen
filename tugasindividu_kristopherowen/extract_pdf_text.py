from pathlib import Path
import PyPDF2
pdf_path = Path(r'C:\Users\User\AppData\Local\Packages\5319275A.WhatsAppDesktop_cv1g1gvanyjgm\LocalState\sessions\1BB6B8E1435EF65C20FBE2647344E82EE689E945\transfers\2026-20\Tugas_Flutter_Firebase_Catatan_Kuliah.pdf')
reader = PyPDF2.PdfReader(str(pdf_path))
print(f'PAGES: {len(reader.pages)}')
for i, page in enumerate(reader.pages[:5], start=1):
    text = page.extract_text() or ''
    print('-' * 40)
    print(f'PAGE {i}')
    print(text[:4000])
