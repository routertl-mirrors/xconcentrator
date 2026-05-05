# Xconcentrator - Scalable data concentrator based on baseline interconnection network for triggerless DAQ - sources 

This repository contains the sources of the high speed data concentrator based on the baseline interconnection network with reversed outputs. The design efficiently concentrates data from multiple data streams without inserting empty data into the stream and without a necessity to use very high clock speed for browsing the data.
The solution is described in the paper https://doi.org/10.3390/electronics13010081 . Please reference that article if you use my concentrator.

That is an extended version of the concentrator available in https://gitlab.com/WZabISE/concentrator , and described in https://doi.org/10.3390/electronics12061437 .

To run simulation, you must have GHDL and GTKWave installed. You may run `make reader` to run the simulation and view its results in GTKWave. Of course, you need to add the signals to be displayed.

