#!/bin/bash

iverilog -g2012 \
-o sim.out \
../rtl/pipeline_register.sv \
../tb/tb_pipeline_register.sv

vvp sim.out
