# RailDriver

ORTS-MG supports [RailDriver](http://raildriver.com/) Train Cab Controller out of the box.
In particular, there is built-in support for calibration, so no 3rd party drivers or tools are needed.

For detailed review and in place for documentation, please see this excellent article at [MSTS Roundhouse](http://msts-roundhouse.vnxglobal.com/archives/669).

When starting the game, RailDriver must be explicitly activated using the keyboard. Before activating, set the cab controller levers and knobs to the desired positions: their positions can affect the simulator immediately upon activation.
While inactive, no RailDriver input is processed, so RailDriver cannot activate itself. Its Run/Stop button (button 14 by default) can deactivate it once active, but reactivation requires the keyboard. This intentional restriction prevents uncontrolled behavior at startup.

The train-brake handle's emergency position operates the brake controller independently of the emergency pushbutton. Moving the handle out of emergency restores the demand corresponding to its position without changing the pushbutton state.
For PBL2 controllers, normal train-brake demand below 40% selects release, 40-60% selects lap, and above 60% selects apply. Emergency is selected only in the handle's emergency range, or by a separate emergency source.

Like any other action in game, the key to activate RailDriver can be configured in the Options from Menu. By default, it uses the "`" tick, which on US English keyboard layout is the key left from "1" on the number row.  

![RailDriver Activation Key](./media/RailDriverActivation.png)
