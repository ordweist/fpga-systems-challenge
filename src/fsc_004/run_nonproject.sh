#!/bin/bash

export SRC_DIR=$(pwd)
PROJ_DIR="${SRC_DIR}/../../projects"

workdir=${PROJ_DIR}/"fsc_004"

rm -rf ${workdir}
mkdir -p ${workdir} && cd ${workdir}

vivado -mode batch -source ${SRC_DIR}/fsc_004_nonproject.tcl -notrace

cd -
