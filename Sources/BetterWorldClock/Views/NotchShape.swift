import SwiftUI

/// Hardware-merged MacBook notch silhouette: concave top fillets flaring into the top bezel,
/// and smooth convex bottom corners. Animates cleanly between collapsed and expanded states.
struct NotchShape: Shape {
    var topCornerRadius: CGFloat
    var bottomCornerRadius: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(topCornerRadius, bottomCornerRadius) }
        set {
            topCornerRadius = newValue.first
            bottomCornerRadius = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let topR = min(topCornerRadius, rect.width / 4, rect.height / 2)
        let botR = min(bottomCornerRadius, (rect.width - topR * 2) / 2, rect.height - topR)

        var path = Path()
        // Start at top-left outer ear
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        // Concave curve down into the left vertical edge
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + topR, y: rect.minY + topR),
            control: CGPoint(x: rect.minX + topR, y: rect.minY)
        )
        // Left vertical edge
        path.addLine(to: CGPoint(x: rect.minX + topR, y: rect.maxY - botR))
        // Bottom-left convex corner
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + topR + botR, y: rect.maxY),
            control: CGPoint(x: rect.minX + topR, y: rect.maxY)
        )
        // Bottom horizontal edge
        path.addLine(to: CGPoint(x: rect.maxX - topR - botR, y: rect.maxY))
        // Bottom-right convex corner
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - topR, y: rect.maxY - botR),
            control: CGPoint(x: rect.maxX - topR, y: rect.maxY)
        )
        // Right vertical edge
        path.addLine(to: CGPoint(x: rect.maxX - topR, y: rect.minY + topR))
        // Concave curve up into the top-right outer ear
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.maxX - topR, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}
