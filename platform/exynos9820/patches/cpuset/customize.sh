INIT_RC="$WORK_DIR/vendor/etc/init/init.exynos9820.rc"

# Without them SurfaceFlinger stays in the root cpuset and the framework cannot move it to the big cores
# during animations ("Failed to write '4-7' to /dev/cpuset/cpus"). Found by comparing with YuROM by yuefdev.
if [ ! -f "$INIT_RC" ]; then
    ABORT "File not found: vendor/etc/init/init.exynos9820.rc"
fi

for c in "sf" "foreground-boost"; do
    if grep -q "mkdir /dev/cpuset/$c$" "$INIT_RC"; then
        LOG "- The $c cpuset is already there"
        continue
    fi

    LOG "- Adding the $c cpuset"
    {
        echo ""
        echo "on init"
        echo "    mkdir /dev/cpuset/$c"
        echo "    copy /dev/cpuset/cpus /dev/cpuset/$c/cpus"
        echo "    copy /dev/cpuset/mems /dev/cpuset/$c/mems"
        echo "    chown system system /dev/cpuset/$c"
        for f in "tasks" "cgroup.procs" "cpus"; do
            echo "    chown system system /dev/cpuset/$c/$f"
            echo "    chmod 0664 /dev/cpuset/$c/$f"
        done
    } >> "$INIT_RC"
done

unset INIT_RC
