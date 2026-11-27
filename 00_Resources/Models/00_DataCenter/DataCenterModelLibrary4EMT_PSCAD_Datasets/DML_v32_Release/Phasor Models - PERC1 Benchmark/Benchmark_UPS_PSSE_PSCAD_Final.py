# -*- coding: utf-8 -*-
"""
Created on Wed May  6 13:13:01 2026

@author: nekk698
"""

import os
import sys

import matplotlib.pyplot as plt

sys_path_PSSE=r'C:\Program Files\PTI\PSSE36\36.5\PSSPY313'  #or where else you find the psspy.pyc
sys.path.append(sys_path_PSSE)
PSSE_LOCATION = r"C:\Program Files\PTI\PSSE36\36.5\PSSBIN"
sys.path.append(PSSE_LOCATION)
os.environ['PATH'] = os.environ['PATH'] + ';' +  PSSE_LOCATION
import psse3605
import psspy

local_dir = os.getcwd()
sys.path.append(local_dir)
os.environ['PATH'] += ';' + local_dir

psspy.psseinit(50000)

_i = psspy.getdefaultint()
_f = psspy.getdefaultreal()
_s = psspy.getdefaultchar()

# =============================================================================
# INPUT
# =============================================================================

case_raw = 'Test_DataCenterModel_v5b_Final_No_Feeder.raw'

case_dyr    = 'PERC1_PSSE3605_NoFeeder.dyr'

outFile  = 'No_Feeder_Result.out'    # Output file for dynamic simulation
csvFile  = 'No_Feeder_Result.csv'    # CSV file for output


# =============================================================================
# MAIN
# =============================================================================

psspy.read(0, case_raw) # read raw file

# Note: solve PF after converting network model and factorizing admittance matrix
psspy.fnsl([0,0,0,0,0,0,0,0])

""" settings for efficient simulation """ 
 # Convert loads and prepare for dynamic simulation
psspy.cong(0)  # Convert network model
psspy.conl(0,1,1,[0,0],[ 100.0,0.0,0.0, 100.0])
psspy.conl(0,1,2,[0,0],[ 100.0,0.0,0.0, 100.0])
psspy.conl(0,1,3,[0,0],[ 100.0,0.0,0.0, 100.0])
psspy.ordr(0)  # Reorder buses for efficiency
psspy.fact()   # Factorize admittance matrix
psspy.tysl(0)  # Solve initial steady-state conditions

# Add dyr file
psspy.dyre_new_2([1, 1, 1, 1], case_dyr)

psspy.delete_all_plot_channels()

# channels
psspy.chsb(0,1,[-1,-1,-1,1,1,0])
psspy.chsb(0,1,[-1,-1,-1,1,2,0])
psspy.chsb(0,1,[-1,-1,-1,1,3,0])
psspy.chsb(0,1,[-1,-1,-1,1,4,0])
psspy.chsb(0,1,[-1,-1,-1,1,5,0])
psspy.chsb(0,1,[-1,-1,-1,1,6,0])
psspy.chsb(0,1,[-1,-1,-1,1,7,0])
psspy.chsb(0,1,[-1,-1,-1,1,12,0])
psspy.chsb(0,1,[-1,-1,-1,1,25,0])
psspy.chsb(0,1,[-1,-1,-1,1,26,0])
psspy.chsb(0,1,[-1,-1,-1,1,13,0])


ierr = psspy.voltage_channel([-1,-1,-1,1],'')
ierr = psspy.voltage_channel([-1,-1,-1,2],'')

psspy.dynamics_solution_param_2([99,_i,_i,_i,_i,_i,_i,_i],[1.0,_f, 0.001,0.016664,_f,_f,_f,_f])

 # =============================================================================
 # Run Dynamics - Load Change
 # =============================================================================

 # Start simulation
ierr = psspy.strt_2([0, 0], outFile)

#sys.exit()

psspy.run(0, 29,999,1,999) 

 # =============================================================================
 # Export to CSV
 # =============================================================================

import dyntools
import pandas as pd

chnfobj = dyntools.CHNF(outFile)
sh_ttl, ch_id, ch_data = chnfobj.get_data()
plot_chns = list(range(1, len(ch_id)))
csv_dict = {}
time = ch_data['time']
csv_dict['time'] = time

for chn_idx in plot_chns:
	csv_dict[ch_id[chn_idx]] = ch_data[chn_idx]

df = pd.DataFrame(csv_dict)
df.to_csv(csvFile, index=False)

print(f"Simulation completed. Results saved to {csvFile}")
