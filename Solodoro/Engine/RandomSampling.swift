import Foundation

enum RandomSampling {

    static func beta(alpha: Double, beta b: Double) -> Double {
        let x = gamma(shape: alpha)
        let y = gamma(shape: b)
        return x / (x + y)
    }

    static func gamma(shape: Double) -> Double {
        if shape < 1 {
            let u = Double.random(in: 1e-10..<1)
            return gamma(shape: shape + 1) * pow(u, 1.0 / shape)
        }

        let d = shape - 1.0 / 3.0
        let c = 1.0 / sqrt(9.0 * d)

        while true {
            var x: Double
            var v: Double
            repeat {
                x = standardNormal()
                v = 1.0 + c * x
            } while v <= 0

            v = v * v * v
            let u = Double.random(in: 1e-10..<1)

            if u < 1.0 - 0.0331 * pow(x, 4) {
                return d * v
            }
            if log(u) < 0.5 * x * x + d * (1.0 - v + log(v)) {
                return d * v
            }
        }
    }

    static func standardNormal() -> Double {
        let u1 = Double.random(in: 1e-10..<1)
        let u2 = Double.random(in: 0..<1)
        return sqrt(-2.0 * log(u1)) * cos(2.0 * .pi * u2)
    }
}
