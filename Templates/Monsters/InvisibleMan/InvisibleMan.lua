function o:OnInitTemplate()
    self:SetAIBrain()
	self._AIBrain._lastTimeFreak = -100
end

function o:CustomOnDeath()
    if self._soundSample then
        SOUND3D.Forget(self._soundSample)
        self._soundSample = nil
    end
    if self._shootingSound then
		local e = ENTITY.GetPtrByIndex(self._shootingSound)
		if e then
			ENTITY.Release(e)	-- pozniej fadeout
		end
		self._shootingSound = nil
	end
end
-------------
function o:ShootingSound(start)
	if not start then
		if self._shootingSound then
			local e = ENTITY.GetPtrByIndex(self._shootingSound)		-- potrzebne?
			if e then
				ENTITY.Release(e)
			end
			self._shootingSound = nil
		end
		self:PlaySound("shootend")
	else
		local snd
		snd, self._shootingSound = self:BindRandomSound({"$/actor/mw_invisible_man/iman-weapon-shooting"},16,52)
	end
	self._startShooting = start
end

function o:OnCreateEntity()
	MDL.SetMeshVisibility(self._Entity, "jeans_2sidedShape", false)
	MDL.SetMeshVisibility(self._Entity, "polySurfaceShape3", false)
	MDL.SetMeshVisibility(self._Entity, "warp1", false)
	MDL.SetMeshVisibility(self._Entity, "pCylinderShape1", false)
end

function o:CustomOnGib()
	MDL.SetMeshVisibility(self._Entity, "polySurface9_2sidedShape", false)
	MDL.SetMeshVisibility(self._Entity, "polySurface10_2sidedShape", false)
	MDL.SetMeshVisibility(self._Entity, "polySurface11_2sidedShape", false)
	MDL.SetMeshVisibility(self._Entity, "polySurfaceShape3", false)
	MDL.SetMeshVisibility(self._Entity, "warp1", false)
	MDL.SetMeshVisibility(self._Entity, "pCylinderShape1", false)
end

function o:OnStartAnim(oldAnim)
	if oldAnim == "attack1" then
		if self._startShooting then
			self:PlaySound("shootend")
			self._startShooting = false
			if self._shootingSound then
				local e = ENTITY.GetPtrByIndex(self._shootingSound)
				if e then
					ENTITY.Release(e)	-- pozniej fadeout
				end
				self._shootingSound = nil
			end
			--if debugMarek then Game:Print("przerwany strzaly, to wybrzmiewanie") end
		end
	end
end

