#!/bin/bash

cat > index.html <<'EOF'
${index_html}
EOF

nohup busybox httpd -f -p 8080 &
