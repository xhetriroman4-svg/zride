#!/usr/bin/env python3
import re,pathlib,collections,sys
s=pathlib.Path('app/index.html').read_text()
st=re.sub(r'<script[\s\S]*?</script>','',s)
d=[k for k,v in collections.Counter(re.findall(r'id="([A-Za-z][\w-]*)"',st)).items() if v>1]
print('DUPLICATE DOM IDS:',', '.join(d) if d else 'none')
sys.exit(1 if d else 0)
