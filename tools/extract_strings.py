"""Lists the localizable string keys used in the Swift sources."""
import re, glob, sys, os
root = sys.argv[1] if len(sys.argv) > 1 else '.'
pat = re.compile(r'(?<![A-Za-z_.])(?:Text|Button|Toggle|Section|Label|Picker|Menu|LabeledContent|TextField|ColorPicker)\(\s*"((?:[^"\\]|\\.)*)"'
                 r'|String\(localized:\s*"((?:[^"\\]|\\.)*)"')
keys = set()
for f in glob.glob(os.path.join(root, '**/*.swift'), recursive=True):
    if 'MoreAppsCard' in f:
        continue
    for m in pat.finditer(open(f).read()):
        keys.add(m.group(1) if m.group(1) is not None else m.group(2))
keys |= {"Automatic", "Light", "Dark"}  # LocalizedStringKey literals in AppearanceSetting
for k in sorted(keys):
    print(k)
