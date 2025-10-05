--============================================================================
function IEctoplasmer:OnPrecache()
    Cache:PrecacheActor("Ectoplasmer.CWeapon")
end
--============================================================================
function IEctoplasmer:OnInitTemplate()
    self._Synchronize = self.Synchronize
    self.Synchronize = nil
end
--============================================================================
function IEctoplasmer:OnCreateEntity()
    ENTITY.EnableNetworkSynchronization(self._Entity,true,true)
    --MDL.CreateShadowMap(self._Entity,64)

    local param  = "r"
    if self.Ammo.GreenGoo > self.Ammo.Ectoplasm then param = "k" end
    ENTITY.SetSynchroString(self._Entity,"IEctoplasmer.CItem"..":"..param)

    self:Client_OnCreateEntity(self._Entity,param)
end
--============================================================================
function IEctoplasmer:Client_OnCreateEntity(entity,param)
    local e = ENTITY.Create(ETypes.Billboard,"Script","IEctoplasmer")
    local tex = "HUD/Mw_hud/weapon/ikon_ectoplasm"
    if param == "k" then
        tex = "HUD/Mw_hud/weapon/ikon_green_goo"
    end
    BILLBOARD.SetupCorona(e,1,0,0,0,0,0.25,0,0,0,tex,Color:New(255,255,255,0):Compose(),4,true)
    ENTITY.SetPosition(e,0,-0.7,0)
    ENTITY.RegisterChild(entity,e,true,0)
    WORLD.AddEntity(e)
	if not ENTITY.IsDrawEnabled(entity) then
		ENTITY.EnableDraw(e, false)
	end
end
--============================================================================
--function IEctoplasmer:OnRespawn()
--    local x,y,z = ENTITY.GetPosition(self._Entity)
--    AddObject("FX_ItemRespawn.CActor",1,Vector:New(x,y,z),nil,true)
--end
--============================================================================
function IEctoplasmer:OnTake(player)
    if Game.GMode == GModes.SingleGame or not (Cfg.WeaponsStay and player.EnabledWeapons[self.SlotIndex]) then
        self.TakeFX(player._Entity, self.Ammo.Ectoplasm, self.Ammo.GreenGoo)
    end
    if Game.GMode ~= GModes.SingleGame then
		if Cfg.WeaponsStay then return true end
    end
end
--============================================================================
function IEctoplasmer:TakeFX(pe,aEctoplasm,aGreenGoo)
    local player = EntityToObject[pe]
    local t = Templates["IEctoplasmer.CItem"]
    if player then
        player.EnabledWeapons[t.SlotIndex] = "Ectoplasmer"
		local s = Templates["Ectoplasmer.CWeapon"]
		for i,v in s.s_AmmoDefs do
			player.Ammo[i] = player.Ammo[i] or v
		end
        player.Ammo.Ectoplasm = player.Ammo.Ectoplasm + aEctoplasm
        player.Ammo.GreenGoo = player.Ammo.GreenGoo + aGreenGoo
        player:CheckMaxAmmo()
        if player == Player then
            player:Client_OnTakeWeapon(t.SlotIndex)
            player:PickupFX()
        end
    end

    t:SndEnt("pickup",pe)
end
Network:RegisterMethod("IEctoplasmer.TakeFX", NCallOn.ServerAndAllClients, NMode.Reliable, "euu")
--============================================================================
