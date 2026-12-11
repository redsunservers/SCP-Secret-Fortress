#pragma semicolon 1
#pragma newdecls required

void Native_Setup()
{
	CreateNative("SCPSF_GetClientClass", Native_GetClientClass);
	CreateNative("SCPSF_IsSCP", Native_IsSCP);
	CreateNative("SCPSF_StartMusic", Native_StartMusic);
	CreateNative("SCPSF_StopMusic", Native_StopMusic);
	CreateNative("SCPSF_CanTalkTo", Native_CanTalkTo);
	CreateNative("SCPSF_GetChatTag", Native_GetChatTag);
	CreateNative("SCPSF_GetClientItems", Native_GetClientItems);
	CreateNative("SCPSF_GetClientKills", Native_GetClientKills);
	CreateNative("SCPSF_GetClientDisarmer", Native_GetClientDisarmer);
	CreateNative("SCPSF_GetRoundValue", Native_GetRoundValue);
	CreateNative("SCPSF_GetRoundTime", Native_GetRoundTime);
	CreateNative("SCPSF_GetWaveInfo", Native_GetWaveInfo);
}

public any Native_GetClientClass(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client<0 || client>MaxClients)
		return 0;

	ClassEnum class;
	Classes_GetByIndex(Client[client].Class, class);

	int length = GetNativeCell(3);
	char[] buffer = new char[length];
	strcopy(buffer, length, class.Name);

	int bytes;
	SetNativeString(2, buffer, length, _, bytes);
	return bytes;
}

public any Native_IsSCP(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client>=0 && client<=MaxClients)
		return IsSCP(client);

	return false;
}

public any Native_StartMusic(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client>0 && client<=MaxClients)
	{
		Client[client].NextSongAt = 0.0;
	}
	else if(!NoMusicRound)
	{
		for(int i=1; i<=MaxClients; i++)
		{
			Client[client].NextSongAt = 0.0;
		}
	}

	NoMusicRound = false;
	return 0;
}

public any Native_StopMusic(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client>0 && client<=MaxClients)
	{
		Client[client].NextSongAt = FAR_FUTURE;
		if(Client[client].CurrentSong[0])
		{
			StopSound(client, SNDCHAN_STATIC, Client[client].CurrentSong);
			StopSound(client, SNDCHAN_STATIC, Client[client].CurrentSong);
			Client[client].CurrentSong[0] = 0;
		}
	}
	else
	{
		for(int i=1; i<=MaxClients; i++)
		{
			Client[i].NextSongAt = FAR_FUTURE;
			if(!Client[i].CurrentSong[0] || !IsValidClient(client))
				continue;

			StopSound(i, SNDCHAN_STATIC, Client[i].CurrentSong);
			StopSound(i, SNDCHAN_STATIC, Client[i].CurrentSong);
			Client[i].CurrentSong[0] = 0;
		}
		NoMusicRound = false;
	}
	return 0;
}

public any Native_CanTalkTo(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client<0 || client>MaxClients)
		return false;

	int target = GetNativeCell(2);
	if(target<0 || target>MaxClients)
		return false;

	return Client[client].CanTalkTo[target];
}

public any Native_GetChatTag(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client<0 || client>MaxClients)
		return 0;

	int target = GetNativeCell(2);
	if(target<0 || target>MaxClients)
		return 0;

	int length = GetNativeCell(4);
	char[] buffer = new char[length];
	GetClientChatTag(client, target, buffer, length);
	SetNativeString(3, buffer, length);
	return 0;
}

public any Native_GetClientItems(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client<=0 || client>MaxClients || !IsClientInGame(client))
		return 0;

	int maxlen = GetNativeCell(3);
	int[] indexes = new int[maxlen];
	int count = Items_GetClientIndexes(client, indexes, maxlen);
	SetNativeArray(2, indexes, count);
	return count;
}

public any Native_GetClientKills(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client<=0 || client>MaxClients)
		return 0;

	return Client[client].Kills;
}

public any Native_GetClientDisarmer(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if(client<=0 || client>MaxClients)
		return 0;

	return Client[client].Disarmer;
}

public any Native_GetRoundValue(Handle plugin, int numParams)
{
	if(!Enabled)
		return 0;

	char key[32];
	GetNativeString(1, key, sizeof(key));

	int value;
	Gamemode_GetValue(key, value);
	return value;
}

public any Native_GetRoundTime(Handle plugin, int numParams)
{
	if(!Enabled)
		return -1.0;

	return GetGameTime()-RoundStartAt;
}

public any Native_GetWaveInfo(Handle plugin, int numParams)
{
	if(!Enabled)
		return false;

	float timeLeft;
	int group;
	if(!Gamemode_GetWaveInfo(timeLeft, group))
		return false;

	SetNativeCellRef(1, timeLeft);
	SetNativeCellRef(2, group);
	return true;
}
