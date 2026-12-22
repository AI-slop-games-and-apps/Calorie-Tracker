import QtQuick

Item {
    id: root

    property real calorieRatio: 0.0
    property real proteinRatio: 0.0
    property color calorieColor: "#2563EB"
    property color proteinColor: "#0D9488"
    property color trackColor: "#E2E8F0"
    property real outerStrokeWidth: 8
    property real innerStrokeWidth: 6
    property real ringGap: 4

    onCalorieRatioChanged: canvas.requestPaint()
    onProteinRatioChanged: canvas.requestPaint()
    onCalorieColorChanged: canvas.requestPaint()
    onProteinColorChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()
    onOuterStrokeWidthChanged: canvas.requestPaint()
    onInnerStrokeWidthChanged: canvas.requestPaint()
    onRingGapChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()

    Component.onCompleted: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true
        renderStrategy: Canvas.Immediate

        onAvailableChanged: if (available) requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) {
                return;
            }
            ctx.reset();

            var side = Math.min(width, height);
            if (side <= 4) {
                return;
            }

            var cx = width / 2;
            var cy = height / 2;
            var startAngle = -Math.PI / 2;

            var outerR = Math.max(2, (side / 2) - (root.outerStrokeWidth / 2) - 1);
            var innerR = Math.max(2, outerR - (root.outerStrokeWidth / 2) - root.ringGap - (root.innerStrokeWidth / 2));

            // Outer track (Calories)
            ctx.beginPath();
            ctx.arc(cx, cy, outerR, 0, Math.PI * 2, false);
            ctx.strokeStyle = root.trackColor;
            ctx.lineWidth = root.outerStrokeWidth;
            ctx.lineCap = "round";
            ctx.stroke();

            // Outer arc (Calories)
            var clampedCal = Math.max(0.0, Math.min(1.0, root.calorieRatio));
            if (clampedCal > 0.001) {
                ctx.beginPath();
                ctx.arc(cx, cy, outerR, startAngle, startAngle + (Math.PI * 2 * clampedCal), false);
                ctx.strokeStyle = root.calorieColor;
                ctx.lineWidth = root.outerStrokeWidth;
                ctx.lineCap = "round";
                ctx.stroke();
            }

            // Inner track (Protein)
            if (innerR > root.innerStrokeWidth * 0.6) {
                ctx.beginPath();
                ctx.arc(cx, cy, innerR, 0, Math.PI * 2, false);
                ctx.strokeStyle = root.trackColor;
                ctx.lineWidth = root.innerStrokeWidth;
                ctx.lineCap = "round";
                ctx.stroke();

                var clampedPro = Math.max(0.0, Math.min(1.0, root.proteinRatio));
                if (clampedPro > 0.001) {
                    ctx.beginPath();
                    ctx.arc(cx, cy, innerR, startAngle, startAngle + (Math.PI * 2 * clampedPro), false);
                    ctx.strokeStyle = root.proteinColor;
                    ctx.lineWidth = root.innerStrokeWidth;
                    ctx.lineCap = "round";
                    ctx.stroke();
                }
            }
        }
    }
}
