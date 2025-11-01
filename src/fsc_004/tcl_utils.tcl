proc srl_to_ff { cell } {
    set debug 0

    set net_clk  [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == CLK } ] ]
    set net_ce   [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == CE }  ] ]

    set net_a ""
    lappend net_a [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == A0 }  ] ]
    lappend net_a [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == A1 }  ] ]
    lappend net_a [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == A2 }  ] ]
    lappend net_a [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == A3 }  ] ]

    set net_d    [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == D }   ] ]
    set net_q    [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == Q }   ] ]

    set n 0

    for {set i 0} {$i < 10} {incr i} {
        if { [ lindex $net_a $i ]  == "<const1>"} {
            set n [ expr { $n + (1 << $i) } ]
        }
    }

    set created_cells ""
    set prev_q_net ""

    for {set i 0} {$i < $n} {incr i} {
        set cname ${cell}_fd${i}
        if {$debug} {puts "|iter $i| creating ${cname}"}

        create_cell -reference FDCE ${cname}
        connect_net -net ${net_clk} -objects ${cname}/C
        connect_net -net "<const1>" -objects ${cname}/CE
        connect_net -net "<const0>" -objects ${cname}/CLR
        if {$i == 0} {
            connect_net -net ${net_d} -objects ${cname}/D
        } else {
            if {$debug} {puts "|iter $i| connect_net $prev_q_net to ${cname}/D"}
            connect_net -net ${prev_q_net} -objects ${cname}/D
        }

        if {$i == [expr {$n-1}] } {
            connect_net -net ${net_q} -objects ${cname}/Q
        } else {
            set prev_q_net ${cname}_net
            create_net ${prev_q_net}
            connect_net -net ${prev_q_net} -objects ${cname}/Q
            if {$debug} {puts "|iter $i| create_net ${prev_q_net} and connect to ${cname}/Q"}
        }
        lappend created_cells ${cname}
    }

    remove_cell $cell
    puts "removed ${cell}"
    puts "created ${created_cells}"
}

proc add_sync_ffs { cell } {
    set net_clk  [ get_nets -of [ get_pins -of $cell -filter { REF_PIN_NAME == CLK || REF_PIN_NAME == C } ] ]
    set orig_pin_d [ get_pins -of $cell -filter { REF_PIN_NAME == D } ]
    set orig_net_d [ get_nets -of ${orig_pin_d} ]

    disconnect_net -net ${orig_net_d} -pinlist ${orig_pin_d}

    set fd0_cell sync_ff0_${cell}
    set fd1_cell sync_ff1_${cell}

    create_cell -reference FDCE ${fd0_cell}
    create_net ${fd0_cell}_net

    connect_net -net ${net_clk} -objects ${fd0_cell}/C
    connect_net -net "<const1>" -objects ${fd0_cell}/CE
    connect_net -net "<const0>" -objects ${fd0_cell}/CLR
    connect_net -net ${orig_net_d} -objects ${fd0_cell}/D
    connect_net -net ${fd0_cell}_net -objects ${fd0_cell}/Q

    create_cell -reference FDCE ${fd1_cell}
    create_net ${fd1_cell}_net
    connect_net -net ${net_clk} -objects ${fd1_cell}/C
    connect_net -net "<const1>" -objects ${fd1_cell}/CE
    connect_net -net "<const0>" -objects ${fd1_cell}/CLR
    connect_net -net ${fd0_cell}_net -objects ${fd1_cell}/D
    connect_net -net ${fd1_cell}_net -objects ${fd1_cell}/Q

    connect_net -net ${fd1_cell}_net -objects ${orig_pin_d}

    set_property ASYNC_REG True [ get_cells ${fd0_cell} ]
    set_property ASYNC_REG True [ get_cells ${fd1_cell} ]
}
