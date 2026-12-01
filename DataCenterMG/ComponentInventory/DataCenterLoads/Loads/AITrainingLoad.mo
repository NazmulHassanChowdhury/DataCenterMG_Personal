within DataCenterMG.ComponentInventory.DataCenterLoads.Loads;
model AITrainingLoad "AI-training IT load: ZIP load driven by an internal pulse or an external profile"
  extends BaseClasses.baseZIPScaled;
  import Modelica.Units.SI;

  parameter Boolean useExternalProfile = false
    "= true to drive the load from input uProfile instead of the internal pulse";
  parameter SI.Frequency f_slow = 1.0 "Compute/rest frequency (slow variation)"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));
  parameter Integer n_fast(min=1) = 10 "Compute-block frequency as a multiple of f_slow"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));
  parameter Real D_slow(min=0, max=1) = 0.5 "Fraction of the slow period in compute phase"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));
  parameter Real D_fast(min=0, max=1) = 0.5 "Fraction of each compute block at compute loading"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));
  parameter OpenIPSL.Types.PerUnit P_compute = 1.0 "Compute loading, pu of rated IT power"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));
  parameter OpenIPSL.Types.PerUnit P_rest = 0.3 "Resting load, pu of rated IT power"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));
  parameter SI.Time T_step = 0.005 "Load-step filter time constant"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));
  parameter SI.Time t_start = 1.0 "Start of the pulsing (compute loading before)"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));

  Modelica.Blocks.Interfaces.RealInput uProfile if useExternalProfile
    "External load multiplier (1 = power-flow value), applied to both P and Q"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));

  Signals.AITrainingPulse pulse(
    final f_slow=f_slow,
    final n_fast=n_fast,
    final D_slow=D_slow,
    final D_fast=D_fast,
    final P_compute=P_compute,
    final P_rest=P_rest,
    final T_step=T_step,
    final t_start=t_start) if not useExternalProfile
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));

protected
  Modelica.Blocks.Interfaces.RealInput u_int "Internal load multiplier";
equation
  connect(uProfile, u_int);
  connect(pulse.y, u_int);
  kLoadP = u_int;
  kLoadQ = u_int;
  annotation (Documentation(info="<html>
<p>Aggregate IT (compute) load of an AI data center for phasor-domain studies (Level 1
in the project's fidelity ladder). The OpenIPSL/PSS&reg;E ZIP load is scaled in both P
and Q by either</p>
<ul>
<li>the internal <a href=\"modelica://DataCenterMG.DataCenterLoads.Signals.AITrainingPulse\">AITrainingPulse</a>
(port of PNNL <code>load_ai_train</code>), or</li>
<li>an external multiplier <code>uProfile</code>, e.g. from
<a href=\"modelica://DataCenterMG.DataCenterLoads.Signals.LoadProfilePlayback\">LoadProfilePlayback</a>
or an FMU input.</li>
</ul>
<p><b>Initialization.</b> <code>P_0</code>/<code>Q_0</code> from the power flow are the
values at compute loading (the pulse holds compute loading until <code>t_start</code>).</p>
<p><b>Voltage dependence.</b> Default composition is constant power (<code>S_p</code>),
representing IT load behind a regulated UPS output. To reproduce PNNL's time-varying
resistor, move the load to constant admittance (<code>a=Complex(0,0)</code>,
<code>b=Complex(1,1)</code>). PNNL notes this simplified representation is only
appropriate when the bus voltage is relatively constant (e.g. behind a double-conversion
UPS); it is a poor representation of the response to large voltage deviations, so use
UPS-level models for ride-through studies.</p>
</html>"), Diagram(graphics={Line(
          points={{-100,0},{-60,0}},
          color={0,0,255},
          pattern=LinePattern.Dash)}));
end AITrainingLoad;
