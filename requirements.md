# Testable requirements

| ID | Requirement | Test |
|---|---|---|
| R1 | Track 80 rad/s within 2 rad/s by 1.5 s under the specified load step | testNominalAndLoad |
| R2 | Limit commanded voltage to +/-12 V | Both Simulink tests |
| R3 | Speed dip after a 0.02 N m load step stays below 15 rad/s | testNominalAndLoad |
| R4 | Saturate during a 300 rad/s demand and recover to 40 rad/s within 2 rad/s by 1.5 s | testSaturationAndRecovery |
| R5 | Integral contribution stays below 100 V in the stress case | testSaturationAndRecovery |
