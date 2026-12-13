"""Record 30 seconds of the real app on a dedicated Android emulator.

Uses the app integration API to reset fictional data and operate real widgets.
No physical phone settings or protected storage paths are modified.
"""
import argparse
import os
from pathlib import Path
import shutil
import subprocess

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
with Path('tmp/demo-run.log').open('w', encoding='utf-8') as log:
    driver = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              text=True, encoding='utf-8', errors='replace')
    for line in driver.stdout:
        log.write(line)
        log.flush()
        if 'NOTICE101_DEMO_READY' in line and recording is None:
            recording = subprocess.Popen(adb + ['shell', 'screenrecord', '--time-limit', '30',
                '--bit-rate', '2000000', '/sdcard/notice101-demo.mp4'],
                stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            print('Recording the real app for 30 seconds.', flush=True)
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
output = Path('docs/demo/notice-101.mp4')
output.parent.mkdir(parents=True, exist_ok=True)
# Normalize Android presentation timestamps and cap the native recording at 30s.
subprocess.run([ffmpeg, '-i', str(raw), '-vf',
    'setpts=PTS-STARTPTS,fps=30,tpad=stop_mode=clone:stop_duration=1',
    '-t', '30', '-c:v', 'libx264', '-preset', 'fast', '-crf', '23', '-an',
    '-movflags', '+faststart', '-y', str(output)], check=True, capture_output=True)
print('Recorded', output.resolve())
