enum Clips {
    // Frame number and display duration in seconds.
    typealias Step = (Int,Double)
    static let lift:[Step] = [(19,0.08),(20,0.09),(21,0.10),(22,0.09),(23,0.11),(24,0.08)]
    static let hold:[Step] = [(24,0.5),(25,0.14),(26,0.20),(26,0.52),(25,0.16),(24,0.22)]
    static let jump:[Step] = [(30,0.09),(31,0.15),(32,0.21),(33,0.09),(34,0.10),(33,0.12),(35,0.23)]
}
