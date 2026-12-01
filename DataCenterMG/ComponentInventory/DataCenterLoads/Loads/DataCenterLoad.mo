within DataCenterMG.ComponentInventory.DataCenterLoads.Loads;
model DataCenterLoad
  "Aggregate AI data center load: IT (AI training) + cooling + site support, split by PUE"
  extends OpenIPSL.Electrical.Essentials.pfComponent(
    final enabledisplayPF=false,
    final enablefn=false,
    final enableV_b=false,
    final enableS_b=true,
    final enableangle_0=true,
    final enablev_0=true,
    final enableQ_0=true,
    final enableP_0=true);
  import Modelica.Units.SI;

  // Site composition
  parameter Real PUE(min=1) = 1.3 "Power usage effectiveness = site power / IT power"
    annotation (Dialog(group="Site composition"));
  parameter Real f_support(min=0, max=1) = 0.05
    "Site-support load as a fraction of the total site load (PNNL: < 0.1)"
    annotation (Dialog(group="Site composition"));
  final parameter SI.ActivePower P_IT = P_0/PUE "IT power at the power-flow point";
  final parameter SI.ActivePower P_sup = f_support*P_0 "Site-support power";
  final parameter SI.ActivePower P_cool = P_0 - P_IT - P_sup "Cooling power";

  // IT load voltage dependence (PSS/E transfer fractions; default constant power)
  parameter Complex a_IT = Complex(0, 0) "IT load: constant-current transfer fraction"
    annotation (Dialog(group="IT load"));
  parameter Complex b_IT = Complex(0, 0) "IT load: constant-admittance transfer fraction"
    annotation (Dialog(group="IT load"));

  // AI training profile
  parameter Boolean useExternalProfile = false
    "= true to drive the IT load from input uIT instead of the internal pulse"
    annotation (Dialog(group="AI training pulse"));
  parameter SI.Frequency f_slow = 1.0 "Compute/rest frequency"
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
  parameter SI.Time t_start = 1.0 "Start of the pulsing"
    annotation (Dialog(group="AI training pulse", enable=not useExternalProfile));

  // Cooling ride-through
  parameter Boolean enableUVTrip = true "Enable cooling undervoltage drop-out and restart"
    annotation (Dialog(tab="Cooling ride-through"));
  parameter OpenIPSL.Types.PerUnit V_trip = 0.7 "Cooling drop-out threshold"
    annotation (Dialog(tab="Cooling ride-through", enable=enableUVTrip));
  parameter SI.Time T_hold = 0.02 "Time below V_trip before drop-out"
    annotation (Dialog(tab="Cooling ride-through", enable=enableUVTrip));
  parameter SI.Time T_restart = 2.0 "Minimum time disconnected before restart"
    annotation (Dialog(tab="Cooling ride-through", enable=enableUVTrip));
  parameter OpenIPSL.Types.PerUnit V_reset = 0.9 "Voltage required to allow restart"
    annotation (Dialog(tab="Cooling ride-through", enable=enableUVTrip));
  parameter Real R_ramp(unit="1/s") = 0.5 "Cooling reconnection ramp rate (pu/s)"
    annotation (Dialog(tab="Cooling ride-through", enable=enableUVTrip));
  parameter SI.Time T_meas = 0.01 "Cooling voltage-measurement time constant"
    annotation (Dialog(tab="Cooling ride-through", enable=enableUVTrip));

  OpenIPSL.Interfaces.PwPin p annotation (Placement(transformation(extent={{-10,90},{10,110}})));
  Modelica.Blocks.Interfaces.RealInput uIT if useExternalProfile
    "External IT load multiplier (1 = power-flow value)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));

  AITrainingLoad itLoad(
    final P_0=P_IT,
    final Q_0=Q_0*P_IT/P_0,
    final v_0=v_0,
    final angle_0=angle_0,
    final S_b=S_b,
    final a=a_IT,
    final b=b_IT,
    final useExternalProfile=useExternalProfile,
    final f_slow=f_slow,
    final n_fast=n_fast,
    final D_slow=D_slow,
    final D_fast=D_fast,
    final P_compute=P_compute,
    final P_rest=P_rest,
    final T_step=T_step,
    final t_start=t_start) "IT (compute) load"
    annotation (Placement(transformation(extent={{-70,-40},{-30,0}})));
  CoolingLoad coolingLoad(
    final P_0=P_cool,
    final Q_0=Q_0*P_cool/P_0,
    final v_0=v_0,
    final angle_0=angle_0,
    final S_b=S_b,
    final enableUVTrip=enableUVTrip,
    final V_trip=V_trip,
    final T_hold=T_hold,
    final T_restart=T_restart,
    final V_reset=V_reset,
    final R_ramp=R_ramp,
    final T_meas=T_meas) "Cooling (VFD) load"
    annotation (Placement(transformation(extent={{-20,-40},{20,0}})));
  SiteSupportLoad supportLoad(
    final P_0=P_sup,
    final Q_0=Q_0*P_sup/P_0,
    final v_0=v_0,
    final angle_0=angle_0,
    final S_b=S_b) "Site-support load"
    annotation (Placement(transformation(extent={{30,-40},{70,0}})));

  SI.ActivePower P "Total active power consumption";
  SI.ReactivePower Q "Total reactive power consumption";
  OpenIPSL.Types.PerUnit v "Terminal voltage magnitude";
equation
  assert(P_cool >= 0, "DataCenterLoad: PUE and f_support give a negative cooling load");
  P = (itLoad.P + coolingLoad.P + supportLoad.P)*S_b;
  Q = (itLoad.Q + coolingLoad.Q + supportLoad.Q)*S_b;
  v = itLoad.v;
  connect(uIT, itLoad.uProfile);
  connect(itLoad.p, p) annotation (Line(points={{-50,0},{-50,40},{0,40},{0,100}}, color={0,0,255}));
  connect(coolingLoad.p, p) annotation (Line(points={{0,0},{0,100}}, color={0,0,255}));
  connect(supportLoad.p, p) annotation (Line(points={{50,0},{50,40},{0,40},{0,100}}, color={0,0,255}));
  annotation (
    Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={
        Rectangle(extent={{-100,100},{100,-100}}, lineColor={28,108,200}, fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(extent={{-70,60},{-30,-60}}, lineColor={0,0,0}, fillColor={215,215,215},
          fillPattern=FillPattern.Solid),
        Rectangle(extent={{-20,60},{20,-60}}, lineColor={0,0,0}, fillColor={215,215,215},
          fillPattern=FillPattern.Solid),
        Rectangle(extent={{30,60},{70,-60}}, lineColor={0,0,0}, fillColor={215,215,215},
          fillPattern=FillPattern.Solid),
        Text(extent={{-100,-64},{100,-96}}, textString="PUE=%PUE"),
        Text(extent={{-150,-110},{150,-150}}, textColor={0,0,255}, textString="%name")}),
    Documentation(info="<html>
<p>Aggregate positive-sequence model of an AI data center for transmission and
microgrid studies (Level 1 of the project's fidelity ladder), assembled from the
PNNL-38817 load taxonomy. Three loads share the terminal:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"3\">
<tr><th>Part</th><th>Power at power-flow point</th><th>Model</th></tr>
<tr><td>IT (compute)</td><td><code>P_IT = P_0/PUE</code></td>
<td><a href=\"modelica://DataCenterMG.DataCenterLoads.Loads.AITrainingLoad\">AITrainingLoad</a>
(pulse or external profile, P and Q)</td></tr>
<tr><td>Cooling</td><td><code>P_cool = P_0 &minus; P_IT &minus; P_sup</code></td>
<td><a href=\"modelica://DataCenterMG.DataCenterLoads.Loads.CoolingLoad\">CoolingLoad</a>
(constant power, UV drop-out/restart)</td></tr>
<tr><td>Site support</td><td><code>P_sup = f_support&middot;P_0</code></td>
<td><a href=\"modelica://DataCenterMG.DataCenterLoads.Loads.SiteSupportLoad\">SiteSupportLoad</a>
(constant impedance)</td></tr>
</table>
<p><code>Q_0</code> is split in the same proportions as <code>P_0</code>, so the model
initializes on the power-flow solution. <code>P_0</code> is the site power at IT
<i>compute loading</i>. PNNL notes PUE near 1.2 for a cool, temperate climate and
1.4&ndash;1.6 for a warm, humid one.</p>
<p><b>Scope and limitations.</b> The IT load is not behind an explicit UPS here: the
UPS output is assumed to keep the IT bus voltage regulated (or the UPS is in bypass).
Ride-through of the IT load and DC-link dynamics belong to the UPS-level models
(Level 2: rectifier + DC link + inverter + battery DC/DC with mode logic), which will
plug into the same terminal. Load variations near or above the phasor-model bandwidth
(&asymp;10&ndash;15&nbsp;Hz) are compared against EMT (PSCAD) through PSD rather than
waveform by waveform.</p>
<p><b>References.</b> PNNL-38817 / LDDL v3.2 (PNNL Data Center Model Library);
NLR/PR-5D00-101251 (generic phasor model for data centers); ERCOT/TAMU PSCAD AI data
center model manual; X. Zhao and J. Zhao, arXiv:2604.06624.</p>
</html>"),
    Diagram(graphics={Line(
          points={{-100,0},{-80,0},{-80,-20},{-60,-20}},
          color={0,0,255},
          pattern=LinePattern.Dash,
          arrow={Arrow.None,Arrow.Filled})}));
end DataCenterLoad;
