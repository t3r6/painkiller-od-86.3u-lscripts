--============================================================================
-- Billboard class
--============================================================================
CBillboard =
{
    Pos = Vector:New(0,0,0),
    Color = Color:New(255,255,255,255),
    Texture = "banka",
    BlendMode = 1,
    Alpha = 0.5,
    Size	= 5,
    Corona =
    {
        Enabled = false,
        FadeInTime	= 0.5,
        FadeOutTime	= 0.5,
        TraceMargin = 1,
        MinDistance	= 5,
        MaxDistance	= 20,
        MinSize	= 0.8,
        OffDistance	= 70,
    },
    _Class = "CBillboard",
}
Inherit(CBillboard,CObject)
--============================================================================
function CBillboard:OnClone(old)
    if old == CBillboard then
        self.Pos = OppositeToCamera()
    else
        self.Pos.X = old.Pos.X - 1
        self.Pos.Z = old.Pos.Z - 1
    end
    self._Entity = nil
end
--============================================================================
function CBillboard:Delete()
    WORLD.RemoveEntity(self._Entity)
    ENTITY.Release(self._Entity)
    self._Entity = nil
end
--============================================================================
function CBillboard:Apply(old)
    if not old or old.Texture ~= self.Texture then
        ENTITY.Release(self._Entity)
        self._Entity = ENTITY.Create(ETypes.Billboard,"Script",self._Name)
    end

    -- tryb konwersji ze swiatel
    self.Visible = nil
    if self.Corona.MinRadius then
        self.Corona.MinSize = self.Corona.MinRadius
        self.Corona.MinRadius = nil
    end
    -- tryb konwersji ze swiatel

    local c = self.Corona
    local ctex = "Particles/"..self.Texture
    BILLBOARD.SetupCorona(self._Entity,self.Alpha,c.FadeInTime,c.FadeOutTime,c.MinSize,c.MinDistance,
         self.Size,c.MaxDistance,c.OffDistance,c.TraceMargin,ctex,self.Color:Compose(),self.BlendMode,not self.Corona.Enabled)
    ENTITY.SetPosition(self._Entity,self.Pos.X,self.Pos.Y,self.Pos.Z)
    WORLD.AddEntity(self._Entity)
end
--============================================================================
--function CBillboard:Synchronize()
    -- synchronization with  C++ object
--    ENTITY.SetPosition(self._Entity,self.Pos.X,self.Pos.Y,self.Pos.Z)
--end
--============================================================================