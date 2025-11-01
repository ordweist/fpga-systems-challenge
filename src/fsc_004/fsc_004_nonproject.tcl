
set git_root [ exec git rev-parse --show-toplevel ]
set fsc ${git_root}/src/fsc_004

#########################################################
# same actions as in settings.tcl, but for nonproject mode

add_files {*}[glob -directory $fsc *.v]
add_files  ${fsc}/constr_synth.xdc

set_part xc7a35tcsg324-1
synth_design -flatten_hierarchy none -no_srlextract -top fsc_004 -mode out_of_context

#########################################################
# post-synth TCL 

source $fsc/tcl_utils.tcl

# foreach cell [ get_cells -filter { REF_NAME == SRL16E } ] { 
#     add_sync_ffs $cell
# }
add_sync_ffs [ get_cells tmp_4_reg_srl5 ]

puts "WNS = [get_property SLACK [get_timing_path -quiet]]"
report_cdc

write_checkpoint -force ${git_root}/dcps/fsc_004_postsynth.dcp

# start_gui