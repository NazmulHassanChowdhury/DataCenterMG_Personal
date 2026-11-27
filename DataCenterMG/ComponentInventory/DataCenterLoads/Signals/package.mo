within DataCenterMG.ComponentInventory.DataCenterLoads;
package Signals "Normalized load-profile generators for data center IT load"
  extends Modelica.Icons.SourcesPackage;
  annotation (Documentation(info="<html>
<p>Blocks that produce a <b>dimensionless multiplier</b> applied to the power-flow
consumption of a load. By convention the output is <code>1</code> at initialization,
so the dynamic model starts from the power-flow solution (OpenIPSL convention).</p>
</html>"));
end Signals;
