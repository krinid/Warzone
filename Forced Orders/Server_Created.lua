function Server_Created (game, settings)
    print ("[SERVER CREATED] START");

	--this works to change the kill rates, but generates an error if >1.0
	-- print ("[PRE]  OffenseKillRate " .. tostring (settings.OffenseKillRate) .. ", DefenseKillRate " ..tostring (settings.DefenseKillRate).. ", killRatesModified " ..tostring (settings.KillRatesAreModified));
	-- settings.OffenseKillRate = 1.5;
	-- settings.DefenseKillRate = 1.3;
	-- print ("[POST] OffenseKillRate " .. tostring (settings.OffenseKillRate) .. ", DefenseKillRate " ..tostring (settings.DefenseKillRate).. ", killRatesModified " ..tostring (settings.KillRatesAreModified));

    -- for k,v in pairs (settings.Cards) do
    --     print (k,v.CardID);
    -- end

    --enable Airlift if Airstrike module is enabled
    if (Mod.Settings.ActiveModules ~= nil and Mod.Settings.ActiveModules.Airstrike == true) then
        --check if Airlift card is enabled
        --print (WL.TurnPhase.ToString(WL.TurnPhase.SanctionCards));   --  <--- this works, it displays "SanctionCards"
        --print (WL.CardID.ToString(WL.CardID.Airlift)); -- <--- doesn't work b/c this isn't an Enum, it's just a constant

        print ("Airstrike enabled==true; module present; Airlift enabled=="..tostring (settings.Cards[WL.CardID.Airlift]~=nil)..", Airlift CardID=="..WL.CardID.Airlift);
        WL.TurnPhase.ToString(WL.TurnPhase.SanctionCards)
        --WL.TurnPhase.ToString(...)
        if (settings.Cards[WL.CardID.Airlift]==nil) then
            print ("[ENABLE AIRLIFT]");
            local cardGameAirlift = WL.CardGameAirlift.Create(999, 0, 0.0, 0); --numPieces, minPerTurn, weight, initialPieces
            --reference: WL.CardGameAirlift.Create(numPieces integer, minPerTurn integer, weight number, initialPieces integer) (static) returns CardGameAirlift:
            local newSettings = settings;
            local newCards = settings.Cards;
            newSettings.Cards[WL.CardID.Airlift] = cardGameAirlift;
            newCards[WL.CardID.Airlift] = cardGameAirlift;

            --not sure why but must re-assign all the existing cards again; probably something to do with how Lua handles non-contiguous element arrays
            for k, v in pairs(game.Settings.Cards) do
                newCards[k] = v;
            end
            settings.Cards = newCards;
        end
        print ("Airstrike enabled==true; module present; Airlift enabled=="..tostring (settings.Cards[WL.CardID.Airlift]~=nil)..", Airlift CardID=="..WL.CardID.Airlift);
    end
    --for k,v in pairs (settings.Cards) do
    --  print (k,v.CardID);
    --end

    print ("[SERVER CREATED] END");
end