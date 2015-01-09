#!/bin/bash

# parameters:
# - $1: Name of the output file with all the logs, dump.txt by default.

# protect against multiple inclusion
if [ $FILE_RUNME ]; then
	return 0
else
	FILE_RUNME=DONE
fi

source cpu.sh
source governor.sh
source special-tests.sh

OUTFILE=${1-dump}

cpufreq_test()
{
	echo "*** RUNNING CPUFREQ SANITY TESTS ***"
	echo "===================================="
	echo ""

	count=$(count_cpufreq_managed_cpus)
	if [ $count = 0 ]; then
		echo "No cpu is managed by cpufreq core, exiting"
		exit;
	else
		echo "CPUFreq manages: $count CPUs"
		echo ""
	fi

	# Detect & print which CPUs aren't managed by cpufreq
	print_unmanaged_cpus

	# read/update all cpufreq files
	read_all_cpufreq_files
	update_all_cpufreq_files

	# hotplug cpus
	hotplug_1_by_1 5
	hotplug_together 5

	# Test all governors
	shuffle_governors_for_all_cpus 1

	# Test all frequencies
	shuffle_frequency_for_all_cpus 2
}

# Check validity of arguments
if [ "$1" = "-h" -o "$1" = "--help" ]; then
	echo "Usage: $0 <output-file-for-kernel-dumps>"
	exit
fi

call_routine cpufreq_test $OUTFILE
