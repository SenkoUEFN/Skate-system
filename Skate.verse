#   |-->|-Name--------------------->|-Access--->|-Type/Parameters------------------>|-Parameters/Return------------------------>|-Comments->>
using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph/KeyframedMovement }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Verse.org/SpatialMath }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Colors/NamedColors }
using { /Verse.org/Assets }
using { /UnrealEngine.com/ControlInput }
using { /Fortnite.com/Input/Character }
using { /Fortnite.com/Playspaces }

skate<public>:= class<final_super>(component)
{
    # Editables --------------------------------------------------------------------------------------------------------------------

    @editable ForwardInput                  :         input_trigger_device  = input_trigger_device{}
    @editable BackwardInput                 :         input_trigger_device  = input_trigger_device{}

    # Variables --------------------------------------------------------------------------------------------------------------------
    
    var PlayerSpeed                         :         [agent] float         = map{}      #M/S

    # Constants --------------------------------------------------------------------------------------------------------------------

    @editable SkateAcceleration             :         float                 = 0.5        #M/S^2
    @editable NaturallySlowDown             :         float                 = 0.4        #M/S^2
    @editable BrakingSlowDown               :         float                 = 1.5        #M/S^2 
    @editable MaxSpeed                      :         float                 = 40.0       #M/S
    @editable MinSpeed                      :         float                 = 0.0        #M/S
    


    OnBeginSimulation               <override>  ()                                  : void =
    {
        for(Player : Entity.GetPlayspaceForEntity[].GetPlayers()):
            InitializePlayer(Player)
        creative_device{}.GetPlayspace().PlayerAddedEvent().Subscribe(InitializePlayer)
        ForwardInput.PressedEvent.Subscribe(SpawnOnForward)
        BackwardInput.PressedEvent.Subscribe(SpawnOnBackward)
    }

    InitializePlayer<public>(Player : player): void =
    {
        if
        {
            Player.IsActive[]
            not PlayerSpeed[Player]
            set PlayerSpeed[Player] = 0.0
        }
        then
        {
            spawn{SetSpeedToPlayer(Player)}
        }
        
    }

    SpawnOnForward<public>(Agent : agent): void =
    {
        spawn{OnForward(Agent)}
    }

    OnForward<public>(Agent : agent)<suspends>: void =
    {
        loop
        {
            Sleep(0.1)
            if(BackwardInput.IsHeld[Agent]) { return }
            if(var Speed : float = PlayerSpeed[Agent])
            {
                if(ForwardInput.IsHeld[Agent])
                {
                    set Speed += 1.0*SkateAcceleration
                    if(Speed >= MaxSpeed)
                    {
                        set Speed = MaxSpeed
                    }
                    if(set PlayerSpeed[Agent] = Speed):
                }      
                else
                {
                    if(Player := player[Agent]):
                        spawn{SlowDownPlayer(Player)}
                    return
                }
            }
        }
    }

    SpawnOnBackward<public>(Agent : agent) : void =
    {
        spawn{OnBackward(Agent)}
    }

    OnBackward<public>(Agent : agent)<suspends> : void =
        {
        loop
        {
            Sleep(0.1)
            if(ForwardInput.IsHeld[Agent]) { return }
            if(var Speed : float = PlayerSpeed[Agent])
            {
                if(BackwardInput.IsHeld[Agent])
                {
                    set Speed -= 1.0*SkateAcceleration*4
                    if(Speed <= MinSpeed)
                    {
                        set Speed = MinSpeed
                    }
                    if(set PlayerSpeed[Agent] = Speed):
                }      
                else
                {
                    if(Player := player[Agent]):
                        spawn{SlowDownPlayer(Player)}
                    return
                }
            }
        }
    }    

    SlowDownPlayer<public>(Player : player)<suspends> : void =
    {
        loop
        {
            race:
                block
                {
                    Sleep(0.1)
                    if(var Speed : float = PlayerSpeed[Player])
                    {
                        set Speed -= 1.0*SkateAcceleration
                        if(Speed <= MinSpeed)
                        {
                            set Speed = MinSpeed
                            if(set PlayerSpeed[Player] = Speed){ return }
                        }
                        if(set PlayerSpeed[Player] = Speed):
                    }
                }
                block
                {
                    ForwardInput.PressedEvent.Await()
                    return
                }
                block
                {
                    BackwardInput.PressedEvent.Await()
                    return
                }
        }
    }

    SetSpeedToPlayer<public>(Agent : agent)<suspends> : void =
    {
        loop
        {
            Sleep(0.1)
            if(Char := Agent.GetFortCharacter[], Speed := PlayerSpeed[Agent])
            {
                Print("Speed = {Speed} m/s")
                LocalForward := Char.GetViewRotation().GetLocalForward()
                SpeedVector := (/UnrealEngine.com/Temporary/SpatialMath:)vector3{X := LocalForward.X*Speed, Y :=  LocalForward.Y*Speed, Z := 0.0}
                Char.SetLinearVelocity(SpeedVector.ToLUF())
            }
        }
    }
}

