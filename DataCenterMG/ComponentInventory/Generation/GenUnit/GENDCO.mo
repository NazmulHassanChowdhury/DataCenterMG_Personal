within DataCenterMG.ComponentInventory.Generation.GenUnit;
model GENDCO
  "GENROU with stator flux transients (DC-offset torque), per-unit consistent; swing equation inside (PMECH interface)"
  extends BaseClasses.GENDCO_Base(w(fixed=true), delta(fixed=true));
  Modelica.Blocks.Interfaces.RealInput PMECH "Turbine mechanical power (machine base)"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}}), iconTransformation(extent={{-140,40},{-100,80}})));
equation
  der(w) = ((PMECH - D*w)/(w + 1) - Te)/(2*H);
  der(delta) = w_b*w;
  annotation (Icon(graphics={Text(extent={{-90,70},{-50,50}}, textColor={0,0,255}, textString="PMECH"),
        Text(extent={{-60,20},{60,-20}}, textColor={0,0,255}, textString="GENDCO")}),
    Documentation(info="<html><p>GENROU (OpenIPSL) with the stator transformer-voltage terms added: u<sub>d</sub> = k&middot;(d&psi;<sub>d</sub>/dt)/&omega;<sub>b</sub> &minus; &psi;<sub>q</sub> &minus; R<sub>a</sub>i<sub>d</sub> (same for q), k = (X&quot;+Xext)/X&quot;. Initialized in steady state (d&psi;/dt = 0).</p>
<p>On a phasor network set Xext to the reactance the machine sees outside its terminals; then the DC offset appears at the network frequency in the torque.</p>
<p>This is <code>BaseClasses.GENDCO_Base</code> plus the OpenIPSL swing equation, so it plugs in wherever an OpenIPSL PSSE machine is used (PMECH interface, generator inertia inside the machine). Equations are unchanged from the earlier GENDCO. Verified by <code>Tests.GENDCO</code>.</p>
<p>For the physical two-ended coupling of the generator inertia use <code>GENDCOTorqueCoupling</code> instead.</p></html>"));
end GENDCO;
