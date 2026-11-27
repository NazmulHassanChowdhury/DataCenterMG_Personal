within DataCenterMG.ComponentInventory.DataCenterLoads.Loads;
model ZIP_ExtInput "PSS/E ZIP load with external multipliers on both P and Q"
  extends BaseClasses.baseZIPScaled;
  parameter Boolean useQInput = false
    "= true to drive Q with its own input; otherwise Q follows uP (constant ratio Q/P)";
  Modelica.Blocks.Interfaces.RealInput uP "Active power multiplier (1 = power-flow value)"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}}),
        iconTransformation(extent={{-140,40},{-100,80}})));
  Modelica.Blocks.Interfaces.RealInput uQ if useQInput
    "Reactive power multiplier (1 = power-flow value)"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}}),
        iconTransformation(extent={{-140,-80},{-100,-40}})));
protected
  Modelica.Blocks.Interfaces.RealInput uQ_int "Internal reactive multiplier";
equation
  connect(uQ, uQ_int);
  if not useQInput then
    uQ_int = uP;
  end if;
  kLoadP = uP;
  kLoadQ = uQ_int;
  annotation (Documentation(info="<html>
<p>Extension of the OpenIPSL/PSS&reg;E ZIP load in which external signals scale the
consumption: <code>P = uP&middot;P_ZIP(v)</code>, <code>Q = uQ&middot;Q_ZIP(v)</code>.
Unlike <code>OpenIPSL.Electrical.Loads.PSSE.Load_ExtInput</code>, which adds an input
to P only, this model drives <b>both P and Q</b>, as agreed for the data center project.
With <code>useQInput = false</code>, Q follows <code>uP</code> (constant power factor).</p>
<p>Both inputs are multipliers relative to the power-flow consumption and must be 1 at
initialization.</p>
</html>"));
end ZIP_ExtInput;
