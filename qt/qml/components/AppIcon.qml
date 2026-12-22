import QtQuick

Item {
    id: root

    property string name: ""
    property color color: "#0F172A"
    property real strokeWidth: 2.0

    implicitWidth: 20
    implicitHeight: 20

    onNameChanged: canvas.requestPaint()
    onColorChanged: canvas.requestPaint()
    onStrokeWidthChanged: canvas.requestPaint()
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

            var s = Math.min(width, height) / 24.0;
            if (s <= 0.05) {
                return;
            }

            ctx.save();
            ctx.translate((width - 24.0 * s) / 2.0, (height - 24.0 * s) / 2.0);
            ctx.scale(s, s);
            ctx.strokeStyle = root.color;
            ctx.fillStyle = root.color;
            ctx.lineWidth = root.strokeWidth;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            var n = root.name;

            if (n === "home") {
                ctx.beginPath();
                ctx.moveTo(3, 10.5);
                ctx.lineTo(12, 3);
                ctx.lineTo(21, 10.5);
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(5, 9.5);
                ctx.lineTo(5, 19.5);
                ctx.lineTo(19, 19.5);
                ctx.lineTo(19, 9.5);
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(9.5, 19.5);
                ctx.lineTo(9.5, 13.5);
                ctx.lineTo(14.5, 13.5);
                ctx.lineTo(14.5, 19.5);
                ctx.stroke();
            } else if (n === "history") {
                var rx = 3.5, ry = 5.0, rw = 17.0, rh = 15.5, rr = 2.5;
                ctx.beginPath();
                ctx.moveTo(rx + rr, ry);
                ctx.lineTo(rx + rw - rr, ry);
                ctx.quadraticCurveTo(rx + rw, ry, rx + rw, ry + rr);
                ctx.lineTo(rx + rw, ry + rh - rr);
                ctx.quadraticCurveTo(rx + rw, ry + rh, rx + rw - rr, ry + rh);
                ctx.lineTo(rx + rr, ry + rh);
                ctx.quadraticCurveTo(rx, ry + rh, rx, ry + rh - rr);
                ctx.lineTo(rx, ry + rr);
                ctx.quadraticCurveTo(rx, ry, rx + rr, ry);
                ctx.closePath();
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(8, 3);
                ctx.lineTo(8, 6.5);
                ctx.moveTo(16, 3);
                ctx.lineTo(16, 6.5);
                ctx.moveTo(3.5, 10);
                ctx.lineTo(20.5, 10);
                ctx.stroke();

                var dots = [[8, 13.8], [12, 13.8], [16, 13.8], [8, 17.2], [12, 17.2]];
                for (var i = 0; i < dots.length; ++i) {
                    ctx.beginPath();
                    ctx.arc(dots[i][0], dots[i][1], 1.1, 0, Math.PI * 2, false);
                    ctx.fill();
                }
            } else if (n === "settings") {
                ctx.beginPath();
                var teeth = 8;
                var outerR = 9.5;
                var innerR = 7.0;
                for (var t = 0; t < teeth; ++t) {
                    var a0 = (t / teeth) * Math.PI * 2 - 0.16;
                    var a1 = (t / teeth) * Math.PI * 2 + 0.16;
                    var a2 = ((t + 0.5) / teeth) * Math.PI * 2 - 0.18;
                    var a3 = ((t + 0.5) / teeth) * Math.PI * 2 + 0.18;
                    if (t === 0) {
                        ctx.moveTo(12 + outerR * Math.cos(a0), 12 + outerR * Math.sin(a0));
                    } else {
                        ctx.lineTo(12 + outerR * Math.cos(a0), 12 + outerR * Math.sin(a0));
                    }
                    ctx.lineTo(12 + outerR * Math.cos(a1), 12 + outerR * Math.sin(a1));
                    ctx.lineTo(12 + innerR * Math.cos(a2), 12 + innerR * Math.sin(a2));
                    ctx.lineTo(12 + innerR * Math.cos(a3), 12 + innerR * Math.sin(a3));
                }
                ctx.closePath();
                ctx.stroke();

                ctx.beginPath();
                ctx.arc(12, 12, 3.0, 0, Math.PI * 2, false);
                ctx.stroke();
            } else if (n === "moon") {
                ctx.beginPath();
                ctx.arc(12, 12, 7.8, 0.35 * Math.PI, 1.85 * Math.PI, false);
                ctx.quadraticCurveTo(11.5, 11.5, 12 + 7.8 * Math.cos(0.35 * Math.PI), 12 + 7.8 * Math.sin(0.35 * Math.PI));
                ctx.closePath();
                ctx.stroke();
            } else if (n === "sun") {
                ctx.beginPath();
                ctx.arc(12, 12, 4.2, 0, Math.PI * 2, false);
                ctx.stroke();

                for (var r = 0; r < 8; ++r) {
                    var ang = (r / 8) * Math.PI * 2;
                    ctx.beginPath();
                    ctx.moveTo(12 + 6.8 * Math.cos(ang), 12 + 6.8 * Math.sin(ang));
                    ctx.lineTo(12 + 9.6 * Math.cos(ang), 12 + 9.6 * Math.sin(ang));
                    ctx.stroke();
                }
            } else if (n === "monitor") {
                var mx = 3.0, my = 4.0, mw = 18.0, mh = 12.0, mr = 2.0;
                ctx.beginPath();
                ctx.moveTo(mx + mr, my);
                ctx.lineTo(mx + mw - mr, my);
                ctx.quadraticCurveTo(mx + mw, my, mx + mw, my + mr);
                ctx.lineTo(mx + mw, my + mh - mr);
                ctx.quadraticCurveTo(mx + mw, my + mh, mx + mw - mr, my + mh);
                ctx.lineTo(mx + mr, my + mh);
                ctx.quadraticCurveTo(mx, my + mh, mx, my + mh - mr);
                ctx.lineTo(mx, my + mr);
                ctx.quadraticCurveTo(mx, my, mx + mr, my);
                ctx.closePath();
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(12, 16);
                ctx.lineTo(12, 20);
                ctx.moveTo(8, 20);
                ctx.lineTo(16, 20);
                ctx.stroke();
            } else if (n === "demo" || n === "demo-off") {
                ctx.beginPath();
                ctx.moveTo(9, 3.5);
                ctx.lineTo(15, 3.5);
                ctx.moveTo(10, 3.5);
                ctx.lineTo(10, 9.2);
                ctx.lineTo(4.8, 18.2);
                ctx.quadraticCurveTo(4.1, 19.6, 5.7, 19.6);
                ctx.lineTo(18.3, 19.6);
                ctx.quadraticCurveTo(19.9, 19.6, 19.2, 18.2);
                ctx.lineTo(14, 9.2);
                ctx.lineTo(14, 3.5);
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(7.4, 14.5);
                ctx.lineTo(16.6, 14.5);
                ctx.stroke();

                if (n === "demo-off") {
                    ctx.beginPath();
                    ctx.moveTo(3.2, 3.2);
                    ctx.lineTo(20.8, 20.8);
                    ctx.stroke();
                }
            } else if (n === "close") {
                ctx.beginPath();
                ctx.moveTo(6, 6);
                ctx.lineTo(18, 18);
                ctx.moveTo(18, 6);
                ctx.lineTo(6, 18);
                ctx.stroke();
            } else if (n === "trash") {
                ctx.beginPath();
                ctx.moveTo(4, 6.5);
                ctx.lineTo(20, 6.5);
                ctx.moveTo(9, 6.5);
                ctx.lineTo(9, 4.2);
                ctx.lineTo(15, 4.2);
                ctx.lineTo(15, 6.5);
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(6.5, 6.5);
                ctx.lineTo(7.5, 19.5);
                ctx.lineTo(16.5, 19.5);
                ctx.lineTo(17.5, 6.5);
                ctx.stroke();

                ctx.beginPath();
                ctx.moveTo(10.5, 10.5);
                ctx.lineTo(10.5, 16);
                ctx.moveTo(13.5, 10.5);
                ctx.lineTo(13.5, 16);
                ctx.stroke();
            } else if (n === "chevron-left") {
                ctx.beginPath();
                ctx.moveTo(15, 6);
                ctx.lineTo(9, 12);
                ctx.lineTo(15, 18);
                ctx.stroke();
            } else if (n === "chevron-right") {
                ctx.beginPath();
                ctx.moveTo(9, 6);
                ctx.lineTo(15, 12);
                ctx.lineTo(9, 18);
                ctx.stroke();
            } else if (n === "plus") {
                ctx.beginPath();
                ctx.moveTo(12, 5);
                ctx.lineTo(12, 19);
                ctx.moveTo(5, 12);
                ctx.lineTo(19, 12);
                ctx.stroke();
            } else if (n === "minus") {
                ctx.beginPath();
                ctx.moveTo(5.5, 12);
                ctx.lineTo(18.5, 12);
                ctx.stroke();
            } else if (n === "check") {
                ctx.beginPath();
                ctx.moveTo(4.5, 12.5);
                ctx.lineTo(9.5, 17.5);
                ctx.lineTo(19.5, 6.5);
                ctx.stroke();
            } else if (n === "search") {
                ctx.beginPath();
                ctx.arc(10.8, 10.8, 6.2, 0, Math.PI * 2, false);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(15.4, 15.4);
                ctx.lineTo(20, 20);
                ctx.stroke();
            } else if (n === "sliders") {
                ctx.beginPath();
                ctx.moveTo(4, 7);
                ctx.lineTo(20, 7);
                ctx.moveTo(4, 12);
                ctx.lineTo(20, 12);
                ctx.moveTo(4, 17);
                ctx.lineTo(20, 17);
                ctx.stroke();

                var knobs = [[9, 7], [15, 12], [11, 17]];
                for (var k = 0; k < knobs.length; ++k) {
                    ctx.beginPath();
                    ctx.arc(knobs[k][0], knobs[k][1], 1.7, 0, Math.PI * 2, false);
                    ctx.fill();
                }
            } else if (n === "arrow-up-right") {
                ctx.beginPath();
                ctx.moveTo(7, 17);
                ctx.lineTo(17, 7);
                ctx.moveTo(9, 7);
                ctx.lineTo(17, 7);
                ctx.lineTo(17, 15);
                ctx.stroke();
            } else if (n === "pie") {
                ctx.beginPath();
                ctx.arc(12, 12, 8.2, 0, Math.PI * 2, false);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(12, 12);
                ctx.lineTo(12, 3.8);
                ctx.moveTo(12, 12);
                ctx.lineTo(19.2, 15.8);
                ctx.stroke();
            }

            ctx.restore();
        }
    }
}
