# From the project root, set M4_DB (absolute target .db) and run dc_shell -f dc/run.tcl.
# Only the technology library defines the area unit. Extra link libraries may be passed as a Tcl list.
set out reports/dc
file mkdir $out
if {![info exists env(M4_DB)] || ![file isfile $env(M4_DB)]} {
    puts "ERROR: set M4_DB to the path of the target library"
    exit 2
}
set_app_var target_library [list $env(M4_DB)]
set_app_var link_library [concat "*" $target_library]
if {[info exists env(M4_LINK)]} {set_app_var link_library [concat $link_library $env(M4_LINK)]}
set period 5.0
if {[info exists env(M4_PERIOD)]} {set period $env(M4_PERIOD)}
if {![string is double -strict $period] || $period <= 0} {exit 2}
set f [open chip.f r]
set sources [split [string trim [read $f]] "\n"]
close $f
file mkdir work/dc/WORK
define_design_lib WORK -path work/dc/WORK
if {![analyze -format verilog -define SYNTHESIS $sources]} {exit 3}
elaborate CoralM4
current_design CoralM4
if {![link]} {exit 4}
uniquify
redirect -file $out/design.rpt {check_design}
redirect -file $out/units.rpt {report_units}
# Provisional functional mode. Exclude reset and disable scan enable.
create_clock -name m4_clk -period $period [get_ports io_aclk_i]
set_case_analysis 0 [get_ports io_te_i]
set_false_path -from [get_ports io_aresetn_i]
set data_in [remove_from_collection [all_inputs] [get_ports {io_aclk_i io_aresetn_i io_te_i}]]
set_clock_uncertainty -setup [expr {0.05*$period}] [get_clocks m4_clk]
set_clock_uncertainty -hold [expr {0.01*$period}] [get_clocks m4_clk]
set_input_delay -max [expr {0.35*$period}] -clock m4_clk $data_in
set_input_delay -min 0 -clock m4_clk $data_in
set_output_delay -max [expr {0.35*$period}] -clock m4_clk [all_outputs]
set_output_delay -min 0 -clock m4_clk [all_outputs]
redirect -file $out/check_timing.rpt {check_timing}
if {![compile -map_effort medium]} {exit 5}
write -format ddc -hierarchy -output work/dc/CoralM4.ddc
redirect -file $out/area.rpt {report_area -hierarchy -nosplit}
redirect -file $out/qor.rpt {report_qor}
redirect -file $out/constraints.rpt {report_constraint -all_violators -nosplit}
redirect -file $out/after.rpt {check_timing}
redirect -file $out/setup.rpt {report_timing -delay_type max -max_paths 20 -nosplit}
redirect -file $out/hold.rpt {report_timing -delay_type min -max_paths 20 -nosplit}
set h [open $out/cells.tsv w]
puts $h "path\tref\tarea"
puts $h "CoralM4\tCoralM4\t[get_attribute [current_design] area]"
foreach_in_collection c [get_cells -hierarchical -filter "is_hierarchical == true"] {
    puts $h "CoralM4/[get_object_name $c]\t[get_attribute $c ref_name]\t[get_attribute $c area]"
}
close $h
set h [open $out/negative.tsv w]
puts $h "check\tendpoint\tslack"
foreach kind {max min} {
    set paths [get_timing_paths -delay_type $kind -slack_lesser_than 0 -nworst 1 -max_paths 100000]
    if {[sizeof_collection $paths] >= 100000} {puts "WARNING: path limit reached for $kind";close $h;exit 6}
    foreach_in_collection path $paths {
        puts $h "$kind\tCoralM4/[get_object_name [get_attribute $path endpoint]]\t[get_attribute $path slack]"
    }
}
close $h
set h [open $out/complete.tsv w]
puts $h "[file tail $env(M4_DB)]\t$period"
close $h
puts "CORAL_M4_DC_DONE"
exit
