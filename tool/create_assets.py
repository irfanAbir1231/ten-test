"""One-time fixture/translation authoring helper. No runtime network requests."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def write(path, value):
    target = ROOT / path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(value, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')

rows = [
    ('classes', 'Class rescheduled', 'ক্লাসের সময় পরিবর্তন', "Tomorrow’s Math class moves from 4 PM to 5 PM.", 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।', '09:45:00', False),
    ('general', 'Holiday notice', 'ছুটির বিজ্ঞপ্তি', 'Classes will be off on Monday for the national holiday.', 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।', '11:59:59', True),
    ('exams', 'Exam reminder', 'পরীক্ষার অনুস্মারক', 'Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.', 'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।', '16:00:01', False),
    ('general', 'App update available', 'অ্যাপের নতুন সংস্করণ এসেছে', 'Update the app to get the latest fixes and features.', 'সর্বশেষ সংশোধন ও ফিচার পেতে অ্যাপ আপডেট করুন।', '17:30:00', True),
    ('classes', 'Live class recording available', 'লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে', 'Yesterday’s English class recording is now available.', 'গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে।', '19:00:00', True),
    ('exams', 'Your exam preparation checklist', 'পরীক্ষার প্রস্তুতির তালিকা', 'Bring your student ID, two pens, and a calculator. Review the practice questions before the test.', 'শিক্ষার্থী পরিচয়পত্র, দুটি কলম ও একটি ক্যালকুলেটর সঙ্গে আনুন। পরীক্ষার আগে অনুশীলনের প্রশ্নগুলো দেখে নিন।', '20:15:00', False),
    ('classes', 'A little extra help with Physics', 'পদার্থবিজ্ঞানে বাড়তি সহায়তা', 'Join the optional Physics practice session at 6 PM. Bring any questions about motion and forces.', 'সন্ধ্যা ৬টায় পদার্থবিজ্ঞানের ঐচ্ছিক অনুশীলন ক্লাসে যোগ দিন। গতি ও বল নিয়ে আপনার প্রশ্নগুলো সঙ্গে আনুন।', '18:20:00', False),
    ('general', 'Make room for a reading break', 'পড়ার ফাঁকে একটু বিরতি', 'Take a short break between study sessions. Rest your eyes, drink some water, and come back refreshed.', 'পড়াশোনার ফাঁকে ছোট বিরতি নিন। চোখকে বিশ্রাম দিন, পানি পান করুন এবং সতেজ হয়ে ফিরে আসুন।', '15:10:00', True),
    ('classes', 'Weekly study materials are here', 'সাপ্তাহিক পড়ার উপকরণ এসেছে', 'The new practice guide covers this week’s English and Math lessons. Open the attachment for the reference page.', 'নতুন অনুশীলন নির্দেশিকায় এই সপ্তাহের ইংরেজি ও গণিতের পাঠ রয়েছে। তথ্যের পাতাটি দেখতে সংযুক্তি খুলুন।', '14:30:00', False),
    ('exams', 'Practice test results published', 'অনুশীলন পরীক্ষার ফল প্রকাশিত', 'Your practice test results are ready. Review the questions you found challenging and discuss them in the next class.', 'অনুশীলন পরীক্ষার ফল প্রস্তুত। কঠিন মনে হওয়া প্রশ্নগুলো আবার দেখুন এবং পরের ক্লাসে আলোচনা করুন।', '13:00:00', True),
    ('general', 'We’d love to hear your ideas', 'আপনার মতামত জানতে চাই', 'Share one thing that could make your learning experience better with your class teacher this week.', 'শেখার অভিজ্ঞতা আরও ভালো করতে পারে এমন একটি পরামর্শ এই সপ্তাহে আপনার শিক্ষককে জানান।', '10:20:00', False),
    ('classes', 'See you at the study circle', 'পাঠচক্রে দেখা হবে', 'Our weekly study circle starts at 3 PM. Bring a friend and one question you would like to work through together.', 'সাপ্তাহিক পাঠচক্র বিকাল ৩টায় শুরু হবে। একজন বন্ধু ও একসঙ্গে সমাধান করতে চান এমন একটি প্রশ্ন নিয়ে আসুন।', '08:15:00', False),
]
notices = []
for i, row in enumerate(rows, 1):
    category, en, bn, body_en, body_bn, time, read = row
    item = dict(id=f'n_{i:03}', category=category, title_en=en, title_bn=bn,
                body_en=body_en, body_bn=body_bn, published_at=time, is_read=read)
    if i in (6, 9): item['attachment'] = 'https://en.wikipedia.org/wiki/Study_skills'
    notices.append(item)
write('assets/data/notices.json', {'notices': notices})

pairs = {
 'app_name': ('notice / 101', 'নোটিশ / ১০১'),
 'notices': ('Notices', 'নোটিশ'),
 'subtitle': ('A little clarity for your school day.', 'পড়াশোনার দিনের সব খবর এক জায়গায়।'),
 'your_board': ('Good to know. Easy to keep up.', 'জেনে রাখুন। এগিয়ে থাকুন।'),
 'board_hint': ('Class updates, exam reminders, and everything in between.', 'ক্লাসের খবর, পরীক্ষার অনুস্মারক এবং আরও অনেক কিছু।'),
 'all': ('All', 'সব'), 'unread': ('Unread', 'অপঠিত'),
 'new': ('New', 'নতুন'), 'read': ('Read', 'পঠিত'), 'saving': ('Saving…', 'সংরক্ষণ হচ্ছে…'),
 'mark_all': ('Mark all read', 'সব পঠিত করুন'),
 'mark_all_scope': ('Mark all notices read, across every category', 'সব বিভাগের সব নোটিশ পঠিত করুন'),
 'mark_read': ('Mark read', 'পঠিত করুন'), 'mark_unread': ('Mark unread', 'অপঠিত করুন'),
 'unread_count': ('{count} unread notices', '{count}টি অপঠিত নোটিশ'),
 'all_notices': ('ALL NOTICES', 'সব নোটিশ'), 'unread_notices': ('UNREAD NOTICES', 'অপঠিত নোটিশ'),
 'time_order': ('School updates', 'স্কুলের খবর'),
 'category_all': ('Everything', 'সব বিভাগ'), 'category_classes': ('Classes', 'ক্লাস'),
 'category_exams': ('Exams', 'পরীক্ষা'), 'category_general': ('General', 'সাধারণ'),
 'footer': ('A small space to stay in the loop.', 'সব খবরের সঙ্গে থাকার ছোট্ট জায়গা।'),
 'loading': ('Getting your notices…', 'আপনার নোটিশ আনা হচ্ছে…'),
 'load_error_title': ('Couldn’t load notices', 'নোটিশ আনা যায়নি'),
 'load_error_body': ('Something got in the way. Give it another try.', 'একটু সমস্যা হয়েছে। আবার চেষ্টা করুন।'),
 'offline': ('You’re offline. Check your connection and try again.', 'আপনি অফলাইনে আছেন। সংযোগ দেখে আবার চেষ্টা করুন।'),
 'retry': ('Retry', 'আবার চেষ্টা'), 'refresh': ('Refresh', 'নতুন করে আনুন'),
 'refresh_failed': ('Couldn’t refresh. Your notices are still here.', 'নতুন খবর আনা যায়নি। আগের নোটিশগুলো আছে।'),
 'empty_title': ('No notices yet', 'এখনও কোনো নোটিশ নেই'),
 'empty_body': ('New notices from your school will show up here.', 'আপনার স্কুলের নতুন নোটিশ এখানে দেখা যাবে।'),
 'caught_up': ("You’re all caught up", 'সব খবর পড়া হয়ে গেছে'),
 'caught_up_body': ('A clear board, a clear head. Come back for the next update.', 'সব খবর জানা হয়ে গেছে। পরের খবরের জন্য আবার আসুন।'),
 'category_empty': ('Nothing here right now', 'এখন এখানে কিছু নেই'),
 'category_empty_body': ('There are no notices matching these filters.', 'এই বাছাই অনুযায়ী কোনো নোটিশ নেই।'),
 'view_all': ('View all notices', 'সব নোটিশ দেখুন'), 'clear_filters': ('Clear category filter', 'বিভাগের বাছাই সরান'),
 'read_failed': ('Couldn’t mark as read. It’s unread again.', 'পঠিত হিসেবে রাখা যায়নি। আবার অপঠিত করা হয়েছে।'),
 'unread_failed': ('Couldn’t mark as unread. Your previous state is restored.', 'অপঠিত করা যায়নি। আগের অবস্থা ফিরিয়ে আনা হয়েছে।'),
 'batch_failed': ('Couldn’t mark all as read. Your unread notices are restored.', 'সব পঠিত করা যায়নি। অপঠিত নোটিশ ফিরিয়ে আনা হয়েছে।'),
 'marked_read': ('Marked as read', 'পঠিত করা হয়েছে'), 'marked_unread': ('Marked as unread', 'অপঠিত করা হয়েছে'),
 'undo': ('Undo', 'ফিরিয়ে নিন'), 'attachment': ('Open attachment', 'সংযুক্তি খুলুন'),
 'attachment_failed': ('Couldn’t open this attachment.', 'এই সংযুক্তি খোলা যায়নি।'),
 'preferences': ('Make yourself at home', 'নিজের মতো সাজিয়ে নিন'),
 'language': ('Language', 'ভাষা'), 'language_en': ('English', 'English'), 'language_bn': ('বাংলা', 'বাংলা'),
 'appearance': ('Appearance', 'রঙের ধরন'), 'theme_system': ('System', 'সিস্টেম'),
 'theme_light': ('Light', 'হালকা'), 'theme_dark': ('Dark', 'গাঢ়'),
 'done': ('Done', 'সম্পন্ন'), 'debug_tools': ('Demo controls', 'ডেমো নিয়ন্ত্রণ'),
 'debug_hint': ('Debug builds only. Failures happen once; nothing is random.', 'শুধু ডিবাগ সংস্করণে। ত্রুটি একবারই ঘটবে; কোনো কিছু অনিয়মিত নয়।'),
 'fail_load': ('Fail next load once', 'পরের বার নোটিশ আনতে একবার ব্যর্থ'),
 'fail_save': ('Fail next save once', 'পরের বার সংরক্ষণে একবার ব্যর্থ'),
 'empty_dataset': ('Show an empty board', 'খালি বোর্ড দেখান'),
 'simulate_offline': ('Simulate offline', 'অফলাইন অনুকরণ করুন'),
 'reset_data': ('Reset fictional notice data', 'নমুনা নোটিশ ফিরিয়ে আনুন'),
 'reset_failed': ('Couldn’t reset the board. Please try again.', 'বোর্ড আগের অবস্থায় আনা যায়নি। আবার চেষ্টা করুন।'),
}
# Use the exact ASCII apostrophe from the assessment's requested English heading.
pairs['caught_up'] = ("You're all caught up", pairs['caught_up'][1])
for index, locale in enumerate(('en', 'bn')):
    write(f'assets/translations/{locale}.json', {key: value[index] for key, value in pairs.items()})
