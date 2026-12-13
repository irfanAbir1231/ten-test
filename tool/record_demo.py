"""Record a captioned 30-second walkthrough on a dedicated Android emulator.

Uses the app integration API to reset fictional data and operate real widgets.
No physical phone settings or protected storage paths are modified.
"""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
from time import monotonic

CAPTIONS = {
    'LOAD': 'Load the notice board',
    'OPEN': 'Open a notice  |  Unread count falls from 7 to 6',
    'FAIL': 'Save fails  |  The notice returns to New',
    'RETRY': 'Tap RETRY  |  Save succeeds',
    'ALL': 'Mark all read  |  Unread shows caught up',
    'SWIPE': 'Swipe a card  |  Mark it unread',
    'UNDO': 'Tap UNDO  |  Restore its read status',
    'BILINGUAL': 'Switch to Bangla and dark mode',
}
# ADB starts the capture shortly after the recorder process is launched.
CAPTURE_STARTUP = 0.65

parser = argparse.ArgumentParser()
parser.add_argument('--serial', required=True)
parser.add_argument('--flutter', default=shutil.which('flutter'))
args = parser.parse_args()
if not args.serial.startswith('emulator-'):
    raise SystemExit('Use a dedicated emulator for reproducible recording.')
sdk = Path(os.environ.get('ANDROID_SDK_ROOT', r'C:\Android\Sdk'))
adb = [str(sdk / 'platform-tools' / ('adb.exe' if os.name == 'nt' else 'adb')), '-s', args.serial]
command = [args.flutter, 'drive', '--driver=test_driver/integration_test.dart',
           '--target=integration_test/demo_test.dart', '-d', args.serial]
Path('tmp').mkdir(exist_ok=True)
recording = None
started = None
steps = {'LOAD': 0.0}
with Path('tmp/demo-run.log').open('w', encoding='utf-8') as log:
    driver = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              text=True, encoding='utf-8', errors='replace')
    for line in driver.stdout:
        log.write(line)
        log.flush()
        if 'NOTICE101_DEMO_READY' in line and recording is None:
            started = monotonic()
            recording = subprocess.Popen(adb + ['shell', 'screenrecord', '--time-limit', '42',
                '--bit-rate', '5000000', '/sdcard/notice101-demo.mp4'],
                stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            print('Recording the walkthrough on Android.', flush=True)
        if 'NOTICE101_DEMO_STEP ' in line and started is not None:
            step = line.split('NOTICE101_DEMO_STEP ', 1)[1].strip()
            steps[step] = monotonic() - started - CAPTURE_STARTUP
    result = driver.wait()
if result != 0:
    raise SystemExit('Demo test failed; inspect tmp/demo-run.log')
if recording is None:
    raise SystemExit('Demo never reached its ready signal')
stdout, stderr = recording.communicate(timeout=15)
if recording.returncode:
    raise SystemExit(stderr.decode(errors='replace'))
raw = Path('tmp/notice101-native-recording.mp4')
subprocess.run(adb + ['pull', '/sdcard/notice101-demo.mp4', str(raw)], check=True)
ffmpeg = shutil.which('ffmpeg')
if ffmpeg is None:
    try:
        import imageio_ffmpeg
        ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
    except ImportError:
        raise SystemExit('Install ffmpeg or run: python -m pip install imageio-ffmpeg')
if tuple(steps) != (*CAPTIONS, 'END'):
    raise SystemExit(f'Missing or out-of-order demo steps: {list(steps)}')

output = Path('docs/demo/notice-101-walkthrough.mp4')
output.parent.mkdir(parents=True, exist_ok=True)
# Keep three seconds of the final board. The caption band sits above the footage.
end = steps['END'] + 3
scale = 30 / end
font = 'assets/fonts/Inter.ttf'
filters = [f'trim=end={end:.3f}', f'setpts={scale:.9f}*(PTS-STARTPTS)',
           'fps=30', 'scale=-2:2280', 'pad=1080:2400:(ow-iw)/2:120:color=0x151e2e',
           f'drawtext=fontfile={font}:text=NOTICE 101  /  WALKTHROUGH:'
           'fontcolor=0x7dd3e6:fontsize=24:x=50:y=19']
timings = []
for index, (step, caption) in enumerate(CAPTIONS.items(), start=1):
    start = steps[step] * scale
    next_step = list(steps)[index]
    stop = 30 if next_step == 'END' else steps[next_step] * scale
    caption_file = Path(f'tmp/demo-caption-{index}.txt')
    caption_file.write_text(caption, encoding='utf-8')
    filters.append(f'drawtext=fontfile={font}:textfile={caption_file.as_posix()}:'
                   f'fontcolor=white:fontsize=38:x=50:y=55:'
                   f"enable='gte(t,{start:.3f})*lt(t,{stop:.3f})'")
    timings.append(f'{start:05.2f}-{stop:05.2f} {caption}')
Path('tmp/demo-timings.txt').write_text('\n'.join(timings) + '\n', encoding='utf-8')
filters.append('tpad=stop_mode=clone:stop_duration=1')
subprocess.run([ffmpeg, '-v', 'error', '-i', str(raw), '-vf', ','.join(filters),
    '-t', '30', '-c:v', 'libx264', '-preset', 'fast', '-crf', '19', '-an',
    '-movflags', '+faststart', '-y', str(output)], check=True)
print('Recorded', output.resolve())
