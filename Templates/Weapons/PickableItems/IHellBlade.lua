--============================================================================
function IHellBlade:OnPrecache()
    Cache:PrecacheActor("HellBlade.CWeapon")
end
--============================================================================
function IHellBlade:OnInitTemplate()
    self._Synchronize = self.Synchronize
    self.Synchronize = nil
end
--============================================================================
function IHellBlade:OnCreateEntity()
    ENTITY.EnableNetworkSynchronization(self._Entity,true,true)

    local param  = "h"
    if self.Ammo.DarkEnergy > self.Ammo.Skulls then param = "b" end
    ENTITY.SetSynchroString(self._Entity,"IHellBlade.CItem"..":"..param)

    self:Client_OnCreateEntity(self._Entity,param)
end
--============================================================================
function IHellBlade:Client_OnCreateEntity(entity,param)
    local e = ENTITY.Create(ETypes.Billboard,"Script","IHellBlade")
    local tex = "HUD/Mw_hud/weapon/ikon_fantom_blades"
    if param == "b" then
        tex = "HUD/Mw_hud/weapon/ikon_dark_energy"
    end
    BILLBOARD.SetupCorona(e,1,0,1,0,0,0.25,0,0,0,tex,Color:New(255,255,255,0):Compose(),4,true)
    ENTITY.SetPosition(e,0,-0.7,0)
    ENTITY.RegisterChild(entity,e,true,0)
    WORLD.AddEntity(e)
	if not ENTITY.IsDrawEnabled(entity) then
		ENTITY.EnableDraw(e, false)
	end
end
--============================================================================
function IHellBlade:OnTake(player)
    if Game.GMode == GModes.SingleGame or not (Cfg.WeaponsStay and player.EnabledWeapons[self.SlotIndex]) then
        self.TakeFX(player._Entity,self.Ammo.Skulls,self.Ammo.DarkEnergy)
    end
    if Game.GMode ~= GModes.SingleGame then
		if Cfg.WeaponsStay then return true end
    end
end
--============================================================================
--function IHellBlade:OnRespawn()
--    local x,y,z = ENTITY.GetPosition(self._Entity)
--    AddObject("FX_ItemRespawn.CActor",1,Vector:New(x,y,z),nil,true)
--end
--============================================================================
function IHellBlade:TakeFX(pe,aSkulls,aDarkEnergy)
    local player = EntityToObject[pe]
    local t = Templates["IHellBlade.CItem"]
    if player then
        player.EnabledWeapons[t.SlotIndex] = "HellBlade"
		local s = Templates["HellBlade.CWeapon"]
		for i,v in s.s_AmmoDefs do
			player.Ammo[i] = player.Ammo[i] or v
		end
        player.Ammo.Skulls = player.Ammo.Skulls + aSkulls
        player.Ammo.DarkEnergy = player.Ammo.DarkEnergy + aDarkEnergy
        player:CheckMaxAmmo()
        if player == Player then
            player:Client_OnTakeWeapon(t.SlotIndex)
            player:PickupFX()
        end
    end

    t:SndEnt("pickup",pe)
end
Network:RegisterMethod("IHellBlade.TakeFX", NCallOn.ServerAndAllClients, NMode.Reliable, "euu")
--============================================================================
