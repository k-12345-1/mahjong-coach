import Foundation

/* The sound of a tile going down, carried over from the web page's own WebAudio graph
   rather than approximated. play/sound.mjs builds it out of two things summed into one
   gain of 0.26: a strike of white noise with the top taken off by a lowpass, gone inside
   twenty milliseconds, and under it a single low sine for the slab itself, damped over
   fifty-five. What that is, is a tile laid on a felted table -- the baize swallows the
   strike and leaves the slab almost no ring.

   The app had been making something else entirely: one resonator at 2.4kHz, which is a
   bright click, and a comment above it claiming to be what the page does. It was not, and
   nobody could hear the difference because of a separate fault that kept the table mute
   from launch.

   The maths is here, apart from AVFoundation, so the check can compile it on the Mac and
   listen to the samples: ./Checks/run.sh */
enum Knock {
    /// the page's figures, every one of them
    static let gain = 0.26          // the knock's own output gain at full strength
    static let cutoff = 900.0       // lowpass centre, before the wander
    static let wander = 240.0       // how far the cutoff roams, either way by half
    static let q = 0.8              // the lowpass's Q
    static let strike = 0.020       // the noise is gone this long after the hit
    static let noiseFor = 0.05      // and the source itself stops here
    static let body = 265.0         // the slab's one resonance
    static let bodyLevel = 0.62
    static let bodyDecay = 0.055
    static let floorLevel = 0.0008  // where both ramps are aimed; WebAudio cannot reach 0
    /// the sine is given its own twenty milliseconds to finish, as the page gives it
    static let length = bodyDecay + 0.02

    /* One knock, rendered. `noise` is the page's own 0.1s of white noise, made once and
       read by every strike; `cutoff` and `body` are the two figures that wander a few per
       cent each hit, so a run of discards is not one recording on a loop. */
    static func samples(rate: Double, noise: [Float], cutoff: Double, body: Double) -> [Float] {
        let count = Int(rate * length)
        guard count > 0, !noise.isEmpty else { return [] }

        /* The RBJ lowpass, which is the filter a BiquadFilterNode of type 'lowpass' is.
           Direct form I, normalised by a0. */
        let w0 = 2 * Double.pi * cutoff / rate
        let alpha = sin(w0) / (2 * q)
        let a0 = 1 + alpha
        let b0 = (1 - cos(w0)) / 2 / a0
        let b1 = (1 - cos(w0)) / a0
        let b2 = b0
        let a1 = -2 * cos(w0) / a0
        let a2 = (1 - alpha) / a0
        var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0

        let step = 2 * Double.pi * body / rate
        var out = [Float](repeating: 0, count: count)
        for i in 0..<count {
            let t = Double(i) / rate

            // the strike, while the source is still running
            let x = t < noiseFor ? Double(noise[i % noise.count]) : 0
            let y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
            x2 = x1; x1 = x; y2 = y1; y1 = y

            /* WebAudio's exponentialRampToValueAtTime, which is the geometric path from
               one value to the other and then a hold -- not a straight line. */
            let hit = pow(floorLevel, min(t, strike) / strike)
            let fade = bodyLevel * pow(floorLevel / bodyLevel, min(t, bodyDecay) / bodyDecay)

            let v = (y * hit + sin(step * Double(i)) * fade) * gain
            out[i] = Float(max(-1, min(1, v)))
        }
        return out
    }

    /// the page makes its noise once per context and every strike reads the same of it
    static func noise(rate: Double) -> [Float] {
        (0..<Int(ceil(rate * 0.1))).map { _ in Float.random(in: -1...1) }
    }

    /// a hit's two wandering figures, as the page rolls them
    static func wanderedCutoff() -> Double { cutoff + Double.random(in: -wander/2...wander/2) }
    static func wanderedBody() -> Double { body * Double.random(in: 0.94...1.06) }
}
