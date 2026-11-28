#!/bin/sh
# Shared publication helper for generation install steps (POSIX sh).
# Owns file replacement only: no table content logic, no parsing (AGENTS.md).
#
# Guarantees (covered by tools/tests/publication_failure.mjs):
#  - A publish unit is all-or-nothing under normal failures: a failed backup
#    or copy rolls back already-replaced files from the journal and removes
#    files that did not exist before. Signals 1/2/15 roll back the same way.
#  - Concurrent installs into one repository serialize on a lock directory
#    located inside the repo (gitignored .tmp). Stale and unknown-owner locks require manual cleanup; neither is
#    auto-deleted.
#  - Restore failures are reported and keep the journal for diagnosis; this is
#    not a crash/kill-safe transaction (see build/plans/publication.md).
#
# Test hooks (never set by production scripts):
#  XDA_PUBLISH_TEST=1 XDA_PUBLISH_FAIL_BACKUP=N   -> Nth backup copy fails
#  XDA_PUBLISH_TEST=1 XDA_PUBLISH_FAIL_COPY_AT=N  -> Nth publish copy fails
#  XDA_PUBLISH_TEST=1 XDA_PUBLISH_FAIL_RESTORE=N  -> Nth restore copy fails

publish_copy() { # publish_copy <src> <dest> <counter-kind>
  if [ "${XDA_PUBLISH_TEST:-}" = 1 ]; then
    case "$3" in
      backup)  PUBLISH_BACKUP_COUNT=$((PUBLISH_BACKUP_COUNT + 1))
               [ "${XDA_PUBLISH_FAIL_BACKUP:-0}" = "$PUBLISH_BACKUP_COUNT" ] && return 1 ;;
      publish) PUBLISH_COPY_COUNT=$((PUBLISH_COPY_COUNT + 1))
               [ "${XDA_PUBLISH_FAIL_COPY_AT:-0}" = "$PUBLISH_COPY_COUNT" ] && return 1 ;;
      restore) PUBLISH_RESTORE_COUNT=$((PUBLISH_RESTORE_COUNT + 1))
               [ "${XDA_PUBLISH_FAIL_RESTORE:-0}" = "$PUBLISH_RESTORE_COUNT" ] && return 1 ;;
    esac
  fi
  cp "$1" "$2"
}

publish_lock() { # publish_lock <repo_root> [joint]
  PUBLISH_LOCK_DIR="$1/.tmp/publish.lock"
  mkdir -p "$1/.tmp" || return 1
  [ ! -L "$1/.tmp" ] && [ ! -L "$1/.tmp/publish.flock" ] || return 1
  if mkdir "$PUBLISH_LOCK_DIR" 2>/dev/null; then
    PUBLISH_LOCKED=1
    # Holding the legacy directory prevents a new joint owner from proceeding.
    # Probe for any joint owner that already passed its directory check.
    if ! flock -nx "$1/.tmp/publish.flock" true; then
      echo 'publish: joint publication lock held or unavailable' >&2
      publish_unlock
      return 1
    fi
    if [ -e "$1/.tmp/publish.pending" ] || [ -L "$1/.tmp/publish.pending" ]; then
      echo 'publish: publication recovery required: run tools/publish_joint.sh --recover' >&2
      publish_unlock
      return 1
    fi
    printf '%s\n' "$$" > "$PUBLISH_LOCK_DIR/pid" || { publish_unlock; return 1; }
    if [ "${2:-}" != joint ] && [ -f "$1/xs/xda/gen/x86/selector.xs" ]; then
      echo 'publish: joint backend graph requires tools/publish_joint.sh' >&2
      publish_unlock
      return 1
    fi
    return 0
  fi
  # Diagnose the owner without deleting its lock. Locks of unknown
  # origin (missing/unreadable/non-numeric pid) are never auto-deleted;
  # inspect and remove manually (plans/publication.md).
  oldpid=$(cat "$PUBLISH_LOCK_DIR/pid" 2>/dev/null || true)
  case "$oldpid" in
    ''|*[!0-9]*)
      echo "publish: refusing lock of unknown origin at $PUBLISH_LOCK_DIR" >&2
      echo "publish: inspect it, then remove with: rm -rf '$PUBLISH_LOCK_DIR'" >&2
      return 1
      ;;
  esac
  if kill -0 "$oldpid" 2>/dev/null; then
    echo "publish: lock held by pid $oldpid ($PUBLISH_LOCK_DIR)" >&2
    return 1
  fi
  # Another installer could replace the observed stale lock before deletion.
  # Fail closed; deleting here could remove a live installer's lock.
  echo "publish: stale lock of dead pid $oldpid; inspect and remove manually: $PUBLISH_LOCK_DIR" >&2
  return 1
}

publish_unlock() {
  if [ "${PUBLISH_LOCKED:-0}" = 1 ]; then
    rm -rf "$PUBLISH_LOCK_DIR"
    PUBLISH_LOCKED=0
  fi
}

publish_rollback() {
  status=$?
  PUBLISH_FAILED=1
  while IFS='	' read -r idx had dest; do
    [ -n "$idx" ] || continue
    if [ "$had" = 1 ]; then
      if ! publish_copy "$PUBLISH_BACKUP/$idx" "$dest" restore; then
        echo "publish: RESTORE FAILED for $dest; journal kept at $PUBLISH_BACKUP/journal" >&2
        PUBLISH_RESTORE_FAILED=1
      fi
    else
      rm -f "$dest"
    fi
  done < "$PUBLISH_BACKUP/journal"
  publish_unlock
  exit "$status"
}

publish_begin() { # publish_begin <backup_dir> <allowed-dest-prefix>
  PUBLISH_BACKUP=$1
  PUBLISH_PREFIX=$2
  PUBLISH_INDEX=0
  PUBLISH_COPY_COUNT=0
  PUBLISH_BACKUP_COUNT=0
  PUBLISH_RESTORE_COUNT=0
  PUBLISH_FAILED=0
  PUBLISH_RESTORE_FAILED=0
  mkdir -p "$PUBLISH_BACKUP" || return 1
  : > "$PUBLISH_BACKUP/journal" || return 1
  trap publish_rollback 0
  trap 'exit 1' 1 2 15
}

publish_record() { # publish_record <dest>
  dest=$1
  case "$dest" in
    "$PUBLISH_PREFIX"/*) ;;
    *) echo "publish: refusing destination outside $PUBLISH_PREFIX: $dest" >&2; exit 1 ;;
  esac
  if [ -L "$dest" ]; then echo "publish: refusing symlink destination: $dest" >&2; exit 1; fi
  if [ -e "$dest" ] && [ ! -f "$dest" ]; then
    echo "publish: refusing non-file destination: $dest" >&2
    exit 1
  fi
  PUBLISH_INDEX=$((PUBLISH_INDEX + 1))
  idx=$PUBLISH_INDEX
  had=0
  if [ -f "$dest" ]; then had=1; fi
  if [ "$had" = 1 ]; then
    if ! publish_copy "$dest" "$PUBLISH_BACKUP/$idx" backup; then
      echo "publish: backup failed for $dest" >&2
      exit 1
    fi
  fi
  printf '%s\t%s\t%s\n' "$idx" "$had" "$dest" >> "$PUBLISH_BACKUP/journal"
}

publish_file() { # publish_file <staged-src> <dest>
  publish_record "$2"
  if ! publish_copy "$1" "$2" publish; then
    echo "publish: copy failed for $dest" >&2
    exit 1
  fi
}

publish_remove() { # publish_remove <reviewed installed artifact>
  [ -f "$1" ] || { echo "publish: missing retirement: $1" >&2; exit 1; }
  publish_record "$1"
  if ! rm "$1"; then
    echo "publish: retirement failed for $1" >&2
    exit 1
  fi
}

publish_commit() {
  printf 'committed\n' >> "$PUBLISH_BACKUP/journal"
  trap - 0 1 2 15
  publish_unlock
}
