//
//  BirdMascot.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/16.
//

import SwiftUI

struct BirdMascot: View {
    var isPuzzled: Bool = false
    
    var body: some View {
        Canvas { ctx, size in
            let scale = size.width / 100
            ctx.scaleBy(x: scale, y: scale)
            
            // 尾
            var tail = Path()
            let tailPoints = [CGPoint(x: 55, y: 72), CGPoint(x: 84, y: 86), CGPoint(x: 82, y: 93), CGPoint(x: 52, y: 81)]
            tail.move(to: tailPoints[0])
            for p in tailPoints.dropFirst() {
                tail.addLine(to: p)
            }
            tail.closeSubpath()
            ctx.fill(tail, with: .color(Color(red: 0.227, green: 0.227, blue: 0.235)))

            // 足
            let orange = Color(red: 1.0, green: 0.584, blue: 0.0)
            for fx in [45.0, 55.0] {
                var feet = Path()
                feet.move(to: CGPoint(x: fx, y: 82))
                feet.addLine(to: CGPoint(x: fx, y: 90))
                feet.move(to: CGPoint(x: fx - 3, y: 91))
                feet.addLine(to: CGPoint(x: fx, y: 90))
                feet.addLine(to: CGPoint(x: fx + 3, y: 91))
                ctx.stroke(feet, with: .color(orange), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
            
            // 体
            let body = Path(ellipseIn: CGRect(x: 21, y: 23, width: 58, height: 62))
            ctx.fill(body, with: .color(.white))
            ctx.stroke(body, with: .color(Color(.systemGray4)), lineWidth: 1.2)
            
            // 目
            let eyeRadius: CGFloat = 3
            for cx in [42.0, 58.0] {
                let eye = Path(ellipseIn: CGRect(x: cx - eyeRadius, y: 48 - eyeRadius, width: eyeRadius * 2, height: eyeRadius * 2))
                ctx.fill(eye, with: .color(.black))
            }
            
            // くちばし
            let beakPoints = [CGPoint(x: 47, y: 54), CGPoint(x: 53, y: 54), CGPoint(x: 50, y: 60)]
            var beak = Path()
            beak.move(to: beakPoints[0])
            for p in beakPoints.dropFirst() {
                beak.addLine(to: p)
            }
            beak.closeSubpath()
            ctx.fill(beak, with: .color(orange))
            
            // 翼
            let wing = Path(ellipseIn: CGRect(x: 61, y: 44, width: 18, height: 32))
            ctx.fill(wing, with: .color(Color(red: 0.847, green: 0.847, blue: 0.863, opacity: 0.8)))
            
            // 頬
            let cheekRadius: CGFloat = 3.5
            for cx in [36.0, 64.0] {
                let cheek = Path(ellipseIn: CGRect(x: cx - cheekRadius, y: 56 - cheekRadius, width: cheekRadius * 2, height: cheekRadius * 2))
                ctx.fill(cheek, with: .color(Color(red: 1.0, green: 0.588, blue: 0.667).opacity(0.7)))
            }
        }
        .rotationEffect(.degrees(isPuzzled ? -7 : 0))
        .overlay(alignment: .topTrailing) {
            if isPuzzled {
                Text("？")
                    .font(.title.bold())
                    .foregroundStyle(Color(.systemGray))
                    .rotationEffect(.degrees(12))
                    .accessibilityHidden(true)
            }
        }
    }
}

#Preview {
    BirdMascot(isPuzzled: true)
        .frame(width: 140, height: 140)
}
