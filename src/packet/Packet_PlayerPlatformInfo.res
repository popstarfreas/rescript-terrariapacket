module PlatformId = {
  type t =
    | None
    | Stadia
    | XBO
    | PSN
    | Editor
    | Nintendo
    | Steam
    | GameCenter
    | Google
    | UnknownPC
    | UnknownMobile
    | UnknownConsole

  let fromInt = n =>
    switch n {
    | 0 => Some(None)
    | 1 => Some(Stadia)
    | 2 => Some(XBO)
    | 3 => Some(PSN)
    | 4 => Some(Editor)
    | 5 => Some(Nintendo)
    | 6 => Some(Steam)
    | 7 => Some(GameCenter)
    | 8 => Some(Google)
    | 9 => Some(UnknownPC)
    | 10 => Some(UnknownMobile)
    | 11 => Some(UnknownConsole)
    | _ => None
    }

  let toInt = self =>
    switch self {
    | None => 0
    | Stadia => 1
    | XBO => 2
    | PSN => 3
    | Editor => 4
    | Nintendo => 5
    | Steam => 6
    | GameCenter => 7
    | Google => 8
    | UnknownPC => 9
    | UnknownMobile => 10
    | UnknownConsole => 11
    }
}

type t = {
  playerId: int,
  platformId: PlatformId.t,
  userId: string,
  platformName: string,
  isHost: bool,
}

let parse = (payload): result<t, ErrorAwarePacketReader.readError> => {
  open ErrorAwarePacketReader
  let reader = PacketFactory.PacketReader.make(payload)
  let? Ok(playerId) = reader->readByte("playerId")
  let? Ok(platform) = reader->readByte("platformId")
  switch PlatformId.fromInt(platform) {
  | None =>
    Error({context: "platformId", error: JsError.make("Unknown platform ID")->JsError.toJsExn})
  | Some(platformId) =>
    let? Ok(userId) = reader->readString("userId")
    let? Ok(platformName) = if platformId == Nintendo {
      reader->readString("platformName")
    } else {
      Ok("")
    }
    let? Ok(isHost) = reader->readBool("isHost")
    Ok({playerId, platformId, userId, platformName, isHost})
  }
}

let toBuffer = (self: t) => {
  open ErrorAwarePacketWriter
  let writer =
    make()
    ->setType(PacketType.PlayerPlatformInfo->PacketType.toInt)
    ->packByte(self.playerId, "playerId")
    ->packByte(PlatformId.toInt(self.platformId), "platformId")
    ->packString(self.userId, "userId")
  let writer = if self.platformId == Nintendo {
    writer->packString(self.platformName, "platformName")
  } else {
    writer
  }
  writer->packBool(self.isHost, "isHost")->data
}
