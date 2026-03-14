class my_env extends uvm_env;

    `uvm_component_utils(my_env)

    my_agent       agt;
    my_scoreboard  sb;
    my_subscriber  sub;

    function new(string name = "my_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = my_agent::type_id::create("agt", this);
        sb  = my_scoreboard::type_id::create("sb", this);
        sub = my_subscriber::type_id::create("sub", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // Connect monitor's analysis port to scoreboard and subscriber
        agt.mon.mon_ap.connect(sb.item_collected_export);
        agt.mon.mon_ap.connect(sub.analysis_export);
    endfunction

endclass