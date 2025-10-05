function o:OnInitTemplate()
    self:ReplaceFunction("_Synchronize","Synchronize")
    self:ReplaceFunction("Synchronize")
end

function o:OnApply()
	MDL.SetRagdollLinearDamping(self._Entity,0.5)
	MDL.SetRagdollAngularDamping(self._Entity,0.5)
	self:EnableRagdoll(true)
	self._enabledRD = true
	self._died = true
	self._deathTimer = 99999
end

function o:AddToTables()
	Actors:Add(self)
	GObjects.ObjNames[self._Name] = true

    if self._Timers and self._Timers.Count > 0 then GObjects.TimerList:Add(self) end
end

function o:RemoveFromTables()
	Actors:FastRemove(self)
    GObjects.TimerList:FastRemove(self)
end