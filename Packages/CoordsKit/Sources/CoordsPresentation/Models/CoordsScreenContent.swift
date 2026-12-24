public enum CoordsScreenContent: Equatable, Sendable {
    case blank
    case locating
    case coordinates(CoordinateCardModel)
    case status(StatusMessage)
}
