import unittest
from motor_reference import Scenario, simulate, LIMIT

class MotorReferenceTests(unittest.TestCase):
    def test_nominal_and_load(self):
        rows=simulate()
        self.assertLess(abs(rows[-1][1]-80),2)
        self.assertLessEqual(max(abs(r[2]) for r in rows),LIMIT)
        before=min(rows,key=lambda r:abs(r[0]-0.49))[1]
        dip=min(r[1] for r in rows if 0.5<=r[0]<=0.8)
        self.assertLess(before-dip,15)
    def test_saturation_and_recovery(self):
        rows=simulate(Scenario(target=300,final_target=40,release=0.45,load=0))
        self.assertTrue(any(abs(r[2])==LIMIT for r in rows))
        self.assertLess(abs(rows[-1][1]-40),2)
        self.assertLess(max(abs(r[3]) for r in rows),100)

if __name__ == "__main__":
    unittest.main()
