within DataCenterMG.ComponentInventory.Generation.Examples.Data;
record CaseOneTPowerFlow "Power flow of FBM case 1-T (Po = 0.9, PF = 0.9 lag at the generator, infinite bus 1.0 pu), solved offline"
  extends Modelica.Icons.Record;
  parameter Real Qo=0.4358899 "Generator reactive power, pu";
  parameter Real vt0=1.1112315, at0=0.2615892 "Generator bus, pu and rad";
  parameter Real vA0=1.0623835, aA0=0.1546559 "Bus A";
  parameter Real vB0=1.0115583, aB0=0.0524463 "Bus B";
  parameter Real Pinf=-0.8838035, Qinf=-0.1694576 "Infinite bus injection, pu";
end CaseOneTPowerFlow;
