class my_test extends uvm_test;

    `uvm_component_utils(my_test)

    my_env env;

    function new(string name = "my_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = my_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        main_sequence seq;
        seq = main_sequence::type_id::create("seq");

        phase.raise_objection(this, "Starting main sequence");
        seq.start(env.agt.sqr);
        phase.drop_objection(this, "Main sequence complete");
    endtask

endclass
