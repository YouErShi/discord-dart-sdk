enum GatewayCloseDisposition { resumable, freshSession, fatal, retry }

GatewayCloseDisposition classifyGatewayCloseCode(int? code) {
  switch (code) {
    case 4004:
    case 4010:
    case 4011:
    case 4012:
    case 4013:
    case 4014:
      return GatewayCloseDisposition.fatal;
    case 4007:
    case 4009:
      return GatewayCloseDisposition.freshSession;
    case null:
    case 1000:
    case 1001:
      return GatewayCloseDisposition.retry;
    default:
      return GatewayCloseDisposition.resumable;
  }
}
