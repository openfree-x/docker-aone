#!/bin/sh
exec find /opt/AOne/ -executable -type f -exec test-libs.sh \{\} +
