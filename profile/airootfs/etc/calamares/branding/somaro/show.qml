// SoMaro OS installer slideshow: animated brand slides
import QtQuick 2.0
import calamares.slideshow 1.0

Presentation {
    id: presentation

    titleColor: "#FFD60A"
    textColor: "#F5F5F2"
    fontFamily: "Montserrat"

    function nextSlide() { presentation.goToNextSlide(); }

    Timer {
        id: advanceTimer
        interval: 3200
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: nextSlide()
    }

    Slide {
        Image {
            anchors.centerIn: parent
            source: "slide-logo.png"
            width: 640; height: 360
            fillMode: Image.PreserveAspectFit
        }
    }

    Slide {
        Image {
            anchors.centerIn: parent
            source: "slide-desktop.png"
            width: 640; height: 360
            fillMode: Image.PreserveAspectFit
        }
    }

    Slide {
        Image {
            anchors.centerIn: parent
            source: "slide-gaming.png"
            width: 640; height: 360
            fillMode: Image.PreserveAspectFit
        }
    }

    Slide {
        Image {
            anchors.centerIn: parent
            source: "slide-tools.png"
            width: 640; height: 360
            fillMode: Image.PreserveAspectFit
        }
    }

    function onActivate() {
        presentation.currentSlide = 0;
    }

    function onLeave() {
    }
}
