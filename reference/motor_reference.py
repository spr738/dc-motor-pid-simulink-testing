"""Independent sampled PID and RK4 motor plant reference."""
from dataclasses import dataclass

@dataclass(frozen=True)
class Scenario:
    target: float = 80.0
    final_target: float = 80.0
    release: float = 2.0
    load: float = 0.02
    load_time: float = 0.5
    stop: float = 1.5

TS = 0.001
DT = TS/10
KP, KI, KD, KAW = 0.5, 8.0, 0.001, 20.0
R, L, KE, KT, J, B, LIMIT = 2.0, 0.05, 0.1, 0.1, 0.001, 0.001, 12.0

def plant(state, voltage, load):
    i, w = state
    return ((voltage-R*i-KE*w)/L, (KT*i-B*w-load)/J)

def add(state, derivative, scale):
    return tuple(x+scale*d for x,d in zip(state,derivative))

def step(state, voltage, load):
    k1=plant(state,voltage,load)
    k2=plant(add(state,k1,DT/2),voltage,load)
    k3=plant(add(state,k2,DT/2),voltage,load)
    k4=plant(add(state,k3,DT),voltage,load)
    return tuple(x+DT*(a+2*b+2*c+d)/6 for x,a,b,c,d in zip(state,k1,k2,k3,k4))

def simulate(s=Scenario()):
    state=(0.0,0.0); integral=0.0; previous=0.0; rows=[]
    for tick in range(round(s.stop/TS)):
        t=tick*TS
        target=0.0 if t<0.05 else (s.target if t<s.release else s.final_target)
        load=s.load if t>=s.load_time else 0.0
        speed=state[1]; error=target-speed
        raw=KP*error+integral-KD*(speed-previous)/TS
        voltage=max(-LIMIT,min(LIMIT,raw))
        rows.append((t,speed,voltage,integral))
        integral += TS*(KI*error+KAW*(voltage-raw))
        previous=speed
        for _ in range(10):
            state=step(state,voltage,load)
    return rows
