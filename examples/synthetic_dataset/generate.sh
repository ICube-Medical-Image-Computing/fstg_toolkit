#!/usr/bin/env bash
# Copyright 2025 ICube (University of Strasbourg - CNRS)
# author: Julien PONTABRY (ICube)
#
# This software is a computer program whose purpose is to provide a toolkit
# to model, process and analyze the longitudinal reorganization of brain
# connectivity data, as functional MRI for instance.
#
# This software is governed by the CeCILL license under French law and
# abiding by the rules of distribution of free software. You can use,
# modify and/or redistribute the software under the terms of the CeCILL
# license as circulated by CEA, CNRS and INRIA at the following URL
# "http://www.cecill.info".
#
# As a counterpart to the access to the source code and rights to copy,
# modify and redistribute granted by the license, users are provided only
# with a limited warranty and the software's author, the holder of the
# economic rights, and the successive licensors have only limited
# liability.
#
# In this respect, the user's attention is drawn to the risks associated
# with loading, using, modifying and/or developing or reproducing the
# software by the user in light of its specific status of free software,
# that may mean that it is complicated to manipulate, and that also
# therefore means that it is reserved for developers and experienced
# professionals having in-depth computer knowledge. Users are therefore
# encouraged to load and test the software's suitability as regards their
# requirements in conditions enabling the security of their systems and/or
# data to be ensured and, more generally, to use and operate it in the
# same conditions as regards security.
#
# The fact that you are presently reading this means that you have had
# knowledge of the CeCILL license and that you accept its terms.

# Generate the synthetic example dataset of the documentation.
#
# Usage: generate.sh [--no-frequent] [OUTPUT_DIR]
#
# The dataset is written into OUTPUT_DIR (default: ./synthetic_dataset). The
# frequent patterns mining step needs Docker; skip it with --no-frequent. The
# Python interpreter can be chosen with the PYTHON environment variable.

set -euo pipefail

FREQUENT=1
if [[ "${1:-}" == "--no-frequent" ]]; then
  FREQUENT=0
  shift
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${1:-synthetic_dataset}"
FSTG="${PYTHON:-python} -m fstg_toolkit"

mkdir -p "$OUTPUT_DIR"
cd "$OUTPUT_DIR"
rm -rf patterns sequences matrices synthetic_dataset.zip
mkdir -p patterns sequences matrices
cp "$SCRIPT_DIR/areas.csv" areas.csv

# [patterns]
# Resting state: visual (areas 1-4), somatomotor (5-8) and default mode (9-13)
# networks, plus a frontoparietal network split into two sub-networks (14-16
# and 17-18).
B="1:4,1,0.7 5:8,2,0.7 9:13,3,0.75 14:16,4,0.65 17:18,4,0.65"

# p1: resting state (one instant)
$FSTG graph simulate -o patterns/baseline pattern "$B" "1,2,0.6 3,4,-0.55"

# p2: transient split of the default mode network (PPi, then PP when it merges)
$FSTG graph simulate -o patterns/dmn_split pattern \
  "$B/1:4,1,0.7 5:8,2,0.7 9:10,3,0.8 11:13,3,0.8 14:16,4,0.65 17:18,4,0.65/$B" \
  "1,2,0.6 3,4,-0.55 6,7,0.6 8,10,-0.55 12,13,0.6 14,15,-0.55" \
  "1,6 2,7 3,8-9 4,10 5,11 6,12 7,13 8-9,14 10,15 11,16"

# p3: reconfiguration of the frontoparietal network (14-16 + 17-18 become
# 14-15 + 16-18: PPi, PO and PP)
$FSTG graph simulate -o patterns/fpn_reconf pattern \
  "$B/1:4,1,0.7 5:8,2,0.7 9:13,3,0.75 14:15,4,0.7 16:18,4,0.7/$B" \
  "1,2,0.6 3,4,-0.55 6,7,0.6 8,9,-0.55 11,12,0.6 13,14,-0.55" \
  "1,6 2,7 3,8 6,11 7,12 8,13"

# p4: transient coupling between the visual and default mode networks (purely
# spatial change)
$FSTG graph simulate -o patterns/vis_dmn_coupling pattern \
  "$B/$B/$B" \
  "1,2,0.6 3,4,-0.55 6,7,0.6 8,9,-0.55 6,8,0.5 11,12,0.6 13,14,-0.55" \
  "1,6 2,7 3,8 4,9 5,10 6,11 7,12 8,13 9,14 10,15"
# [/patterns]

# [subjects]
# 12 subjects x 60 instants: group (control/patient) x session (pre/post) x subject
while read -r name seq; do
  $FSTG graph simulate -o "sequences/$name" sequence \
    patterns/baseline.zip patterns/dmn_split.zip patterns/fpn_reconf.zip patterns/vis_dmn_coupling.zip "$seq"
  $FSTG graph simulate -o "matrices/$name" correlations -t 0.4 "sequences/$name.zip"
done <<'SEQ'
control_pre_S01   p1 10 p3 13 p2 15 p3 12
control_pre_S02   p1 14 p3 22 p3 17
control_pre_S03   p1 8 p3 12 p2 10 p3 9 p3 8
control_post_S01  p1 12 p2 14 p3 10 p3 14
control_post_S02  p1 9 p3 16 p2 12 p2 13
control_post_S03  p1 16 p3 20 p3 17
patient_pre_S04   p1 5 p2 4 p2 6 p4 5 p2 4 p2 5 p4 6 p2 3
patient_pre_S05   p1 3 p2 6 p2 4 p4 5 p2 7 p2 4 p2 5 p2 4
patient_pre_S06   p1 6 p4 5 p2 3 p2 8 p2 7 p4 6 p2 6
patient_post_S04  p1 10 p2 12 p3 9 p4 8 p2 8
patient_post_S05  p1 8 p2 10 p2 12 p3 10 p2 7
patient_post_S06  p1 14 p2 13 p3 12 p2 11
SEQ
# [/subjects]

# [analysis]
$FSTG graph build -t 0.4 -o synthetic_dataset areas.csv matrices/*.npz
$FSTG graph metrics synthetic_dataset.zip
# [/analysis]

if [[ "$FREQUENT" == 1 ]]; then
# [frequent]
  $FSTG graph frequent synthetic_dataset.zip
# [/frequent]
fi
