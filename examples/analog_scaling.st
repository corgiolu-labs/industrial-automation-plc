(*
 * analog_scaling.st — IEC 61131-3 Structured Text (reference example)
 *
 * Scales a raw analog input word into engineering units and flags process
 * alarms with hysteresis. Written the way I handle field instrumentation on
 * Siemens/CODESYS PLCs (e.g. a 4..20 mA level/pressure transmitter). The raw
 * range defaults to the Siemens S7 normalized span (0..27648 = 0..100 %).
 *
 * ILLUSTRATIVE reference example, not proprietary employer code.
 *)

FUNCTION_BLOCK FB_AnalogInputScale
VAR_INPUT
    raw        : INT;            (* PIW from the analog card                *)
    raw_min    : INT  := 5530;   (* 4 mA  ~ 20 % of 27648 (live-zero)       *)
    raw_max    : INT  := 27648;  (* 20 mA = 100 %                           *)
    eng_min    : REAL := 0.0;    (* engineering value at 4 mA               *)
    eng_max    : REAL := 100.0;  (* engineering value at 20 mA              *)
    alarm_hi   : REAL := 90.0;
    alarm_lo   : REAL := 10.0;
    hyst       : REAL := 1.0;    (* alarm hysteresis, engineering units     *)
END_VAR
VAR_OUTPUT
    value      : REAL;           (* scaled engineering value                *)
    wire_break : BOOL;           (* TRUE if current < ~3.6 mA (sensor/wire) *)
    hi_alarm   : BOOL;
    lo_alarm   : BOOL;
END_VAR
VAR
    span_raw   : REAL;
    span_eng   : REAL;
END_VAR

(* --- Live-zero / wire-break detection: below 80 % of 4 mA is suspicious --- *)
wire_break := (raw < (raw_min - (raw_min / 5)));

(* --- Linear scale with a guard against a zero/!inverted span --- *)
span_raw := INT_TO_REAL(raw_max - raw_min);
span_eng := eng_max - eng_min;

IF span_raw > 0.0 THEN
    value := eng_min + (INT_TO_REAL(raw - raw_min) / span_raw) * span_eng;
ELSE
    value := eng_min;            (* misconfigured range -> safe low value   *)
END_IF;

(* clamp to the engineering range *)
IF value > eng_max THEN value := eng_max; END_IF;
IF value < eng_min THEN value := eng_min; END_IF;

(* --- Alarms with hysteresis (latch on threshold, release past hyst) --- *)
IF value >= alarm_hi THEN
    hi_alarm := TRUE;
ELSIF value < (alarm_hi - hyst) THEN
    hi_alarm := FALSE;
END_IF;

IF value <= alarm_lo THEN
    lo_alarm := TRUE;
ELSIF value > (alarm_lo + hyst) THEN
    lo_alarm := FALSE;
END_IF;

END_FUNCTION_BLOCK
