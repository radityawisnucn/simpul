# postgres for pg_dump and the restore drill (same major version as the database), age (ADR-0009) and rclone for R2 (ADR-0028).
FROM postgres:16-alpine@sha256:e7642ac3e515e24afb33f63eb6a21f3326e4c0ae6110129f5ef206ee48502c93
RUN apk add --no-cache age rclone
COPY --chmod=755 backup.sh restore-drill.sh /usr/local/bin/
# 19:15 UTC is 02:15 in Jakarta.
RUN echo '15 19 * * * /usr/local/bin/backup.sh >/proc/1/fd/1 2>&1' >/etc/crontabs/root
ENTRYPOINT []
CMD ["crond", "-f", "-l", "8"]
