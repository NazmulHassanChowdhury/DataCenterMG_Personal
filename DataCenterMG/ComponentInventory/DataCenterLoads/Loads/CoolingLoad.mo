within DataCenterMG.ComponentInventory.DataCenterLoads.Loads;
model CoolingLoad
  "Data center cooling load (VFD-fed): ZIP load with undervoltage drop-out, timed restart and ramped reconnection"
  extends BaseClasses.baseZIPScaled;
  import Modelica.Units.SI;

  parameter Boolean enableUVTrip = true "Enable undervoltage drop-out and restart"
    annotation (Dialog(group="Ride-through"));
  parameter OpenIPSL.Types.PerUnit V_trip = 0.7 "Undervoltage drop-out threshold"
    annotation (Dialog(group="Ride-through", enable=enableUVTrip));
  parameter SI.Time T_hold = 0.02 "Time below V_trip before drop-out"
    annotation (Dialog(group="Ride-through", enable=enableUVTrip));
  parameter SI.Time T_restart = 2.0
    "Minimum time disconnected before restart (controls/process restart)"
    annotation (Dialog(group="Ride-through", enable=enableUVTrip));
  parameter OpenIPSL.Types.PerUnit V_reset = 0.9 "Voltage required to allow restart"
    annotation (Dialog(group="Ride-through", enable=enableUVTrip));
  parameter Real R_ramp(unit="1/s") = 0.5
    "Reconnection ramp rate, pu of the pre-disturbance load per second"
    annotation (Dialog(group="Ride-through", enable=enableUVTrip));
  parameter SI.Time T_meas(min=1e-6) = 0.01
    "Time constant of the voltage measurement used by the drop-out/restart logic"
    annotation (Dialog(group="Ride-through", enable=enableUVTrip));

  discrete Boolean tripped(start=false, fixed=true) "= true while the cooling load is disconnected";
  Real kConnected "Fraction of the cooling load connected (0..1)";
  OpenIPSL.Types.PerUnit v_meas(start=v_0) "Measured (filtered) terminal voltage";
protected
  Boolean uv "Voltage below drop-out threshold";
  discrete SI.Time uvStart(start=0, fixed=true) "Time the voltage fell below V_trip";
  discrete SI.Time tTrip(start=0, fixed=true) "Time of the last drop-out";
  discrete SI.Time tRestore(start=-1e6, fixed=true) "Time of the last restart";
initial equation
  v_meas = v;
equation
  assert(R_ramp > 0, "CoolingLoad: R_ramp must be positive");
  T_meas*der(v_meas) = v - v_meas;
  uv = v_meas < V_trip;
  when uv then
    uvStart = time;
  end when;
  when enableUVTrip and uv and time >= uvStart + T_hold and not pre(tripped) then
    tripped = true;
    tTrip = time;
    tRestore = pre(tRestore);
  elsewhen pre(tripped) and time >= pre(tTrip) + T_restart and v_meas >= V_reset then
    tripped = false;
    tTrip = pre(tTrip);
    tRestore = time;
  end when;
  kConnected = if tripped then 0 else min(1, max(0, (time - tRestore)*R_ramp));
  kLoadP = kConnected;
  kLoadQ = kConnected;
  annotation (Documentation(info="<html>
<p>Aggregate climate-control (cooling) load of a data center. PNNL-38817 notes that
data center pumps and fans are almost all VFD-driven, so the grid-side dynamics are
set by the drive's power-electronic front end rather than by the induction motor and
its mechanical load. The default composition is therefore constant power (ZIP via
<code>S_p</code>, <code>S_i</code>, <code>S_y</code>, <code>a</code>, <code>b</code>).</p>
<p><b>Ride-through.</b> PNNL also notes it is common practice to restart the whole
cooling system after a voltage sag, because many devices are coupled to the same
mechanical process; the cooling load is then temporarily disconnected. This model
represents that behaviour at aggregate level:</p>
<ol>
<li>if the measured voltage <code>v_meas</code> (first-order filter,
<code>T_meas</code>) stays below <code>V_trip</code> for <code>T_hold</code>, the whole load drops out;</li>
<li>after at least <code>T_restart</code>, and once <code>v_meas &ge; V_reset</code>,
it reconnects;</li>
<li>it ramps back at <code>R_ramp</code> pu/s.</li>
</ol>
<p>The measurement filter models the relay transducer and also breaks the algebraic
loop between the trip logic and the network voltage.</p>
<p>The thresholds are site-specific; the defaults are placeholders to be replaced with
GE/synthetic data in Task 2. Where a motor-level model is needed instead (e.g. directly
connected chillers), use the OpenIPSL induction motor / VSD models.</p>
</html>"));
end CoolingLoad;
