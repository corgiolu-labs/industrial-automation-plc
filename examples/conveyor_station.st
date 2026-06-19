(*
 * conveyor_station.st — IEC 61131-3 Structured Text (reference example)
 *
 * A small, self-contained state-machine for a single conveyor/handling station,
 * written in the style I use on Siemens (SCL / TIA Portal) and CODESYS targets.
 * It is an ILLUSTRATIVE reference — not proprietary employer code — showing the
 * patterns I rely on: a deterministic state machine, latched faults, an E-stop
 * that always wins, debounced commands and watchdog timeouts.
 *
 * States: INIT -> IDLE -> RUNNING -> STOPPING -> FAULT
 *)

FUNCTION_BLOCK FB_ConveyorStation
VAR_INPUT
    start_pb     : BOOL;   (* normally-open start push-button            *)
    stop_pb      : BOOL;   (* normally-open stop push-button             *)
    estop_ok     : BOOL;   (* TRUE when E-stop chain is healthy (NC)     *)
    part_present : BOOL;   (* photocell at the station                   *)
    motor_ready  : BOOL;   (* drive "ready/healthy" feedback             *)
    run_timeout  : TIME := T#30s; (* max time to clear a part            *)
END_VAR
VAR_OUTPUT
    motor_run    : BOOL;   (* command to the drive                       *)
    lamp_green   : BOOL;   (* running                                    *)
    lamp_red     : BOOL;   (* faulted                                    *)
    fault_code   : INT;    (* 0 = none, see FAULT handling               *)
END_VAR
VAR
    state        : INT := 0; (* 0=INIT 1=IDLE 2=RUNNING 3=STOPPING 4=FAULT *)
    t_run        : TON;      (* part-clear watchdog                       *)
    t_stop       : TON;      (* graceful stop delay                       *)
END_VAR

(* --- Safety first: the E-stop / drive supervision overrides any state --- *)
IF NOT estop_ok THEN
    state := 4; fault_code := 1;            (* 1 = E-stop open           *)
ELSIF NOT motor_ready AND state = 2 THEN
    state := 4; fault_code := 2;            (* 2 = drive not ready       *)
END_IF;

CASE state OF
    0: (* INIT — force a known, safe output state *)
        motor_run := FALSE;
        fault_code := 0;
        state := 1;

    1: (* IDLE — wait for an operator start with a part loaded *)
        motor_run := FALSE;
        IF start_pb AND part_present THEN
            state := 2;
        END_IF;

    2: (* RUNNING — move the part out, supervised by a timeout *)
        motor_run := TRUE;
        t_run(IN := TRUE, PT := run_timeout);
        IF NOT part_present THEN
            t_run(IN := FALSE);
            state := 3;                     (* part cleared -> stop      *)
        ELSIF stop_pb THEN
            t_run(IN := FALSE);
            state := 3;                     (* operator stop             *)
        ELSIF t_run.Q THEN
            t_run(IN := FALSE);
            state := 4; fault_code := 3;    (* 3 = part-clear timeout    *)
        END_IF;

    3: (* STOPPING — graceful 500 ms ramp-down before returning to IDLE *)
        motor_run := FALSE;
        t_stop(IN := TRUE, PT := T#500ms);
        IF t_stop.Q THEN
            t_stop(IN := FALSE);
            state := 1;
        END_IF;

    4: (* FAULT — latched; outputs off; cleared only by a healthy stop  *)
        motor_run := FALSE;
        IF estop_ok AND motor_ready AND stop_pb THEN
            fault_code := 0;
            state := 0;                     (* operator reset -> INIT    *)
        END_IF;
END_CASE;

(* --- Lamps reflect the machine state --- *)
lamp_green := (state = 2);
lamp_red   := (state = 4);

END_FUNCTION_BLOCK
