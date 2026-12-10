import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services
import qs.sleepysettings.components

// Night light settings: the warmth and the strength side by side (a PairRow), both staged Settings keys applied with the Display
// tab's Apply; services/NightLight.qml (the shell) turns them into the screen shader. The control centre's Night light tile is the switch.
// There is no schedule, place or fade.
Section {
    id: nl
    objectName: "nightLightSection"
    title: "Night light"

    ChoiceRow {
        objectName: "rowNightMode"
        key: "nightMode"
        label: "Mode"
        options: [
            { value: "off", label: "Off" },
            { value: "on", label: "On" },
            { value: "schedule", label: "Scheduled" }
        ]
        info: "Off, always On, or Scheduled between the start and end times below. Clicking the control centre's Night light tile cycles through these three states."
        tags: "night light mode schedule auto"
    }

    PairRow {
        objectName: "pairNightLight"

        NumberRow {
            objectName: "rowNightWarmth"
            key: "nightWarmth"
            label: "Warmth"
            suffix: " K"
            sliderWidth: 110
            info: "How orange the screen gets while night light is on. Lower numbers are warmer; 6500 K changes nothing."
            tags: "night light blue light kelvin temperature color colour"
        }

        NumberRow {
            objectName: "rowNightStrength"
            key: "nightStrength"
            label: "Strength"
            suffix: " %"
            sliderWidth: 110
            info: "How much of that warmth is used. 100 % is the full colour; lower blends it with the normal picture."
            tags: "night light intensity amount"
        }
    }

    FieldRow {
        objectName: "rowNightStart"
        key: "nightStart"
        label: "Start time"
        info: "When scheduled night light turns on (24-hour HH:MM, e.g. 21:00)."
        tags: "night light schedule start from time"
        validate: t => /^([01]?\d|2[0-3]):[0-5]\d$/.test(t.trim()) ? "" : "Use HH:MM (24-hour)"
    }

    FieldRow {
        objectName: "rowNightEnd"
        key: "nightEnd"
        label: "End time"
        info: "When scheduled night light turns off (24-hour HH:MM, e.g. 06:00)."
        tags: "night light schedule end until to time"
        validate: t => /^([01]?\d|2[0-3]):[0-5]\d$/.test(t.trim()) ? "" : "Use HH:MM (24-hour)"
    }
}
