# Carpe Horam — Project Journey

## What I wanted to learn

I wanted to understand how to turn a simple Pomodoro timer into a complete iOS focus app: how to coordinate focus and rest sessions, preserve completed-session data, and make that data useful through statistics. I also wanted to explore how SwiftUI, SwiftData, audio playback, and Live Activities can work together in one small product.

## What inspired the direction

I used the visual references gathered during the project to shape the interface. A segmented Day–Week–Month–Year–Total control informed the statistics period selector. The iOS sound picker inspired the sound menu’s icon-and-title presentation. The timer views developed a distinct visual identity around warm paper colours and static medieval illustrations supplied for Focus, Short Rest, and Long Rest.

The navigation also evolved from a persistent tab bar into a Start screen that opens Focus, Rest, and Stats as full-screen pages. This keeps the timer pages focused and gives each one a clear close action back to Start.

## How discoveries became implementation

The timer flow follows a Pomodoro cycle: a completed 25-minute focus session starts a 5-minute short rest. After the third completed focus session, it starts a 15-minute long rest. Finishing the long rest resets the focus count for the next cycle.

I used a shared `ViewModel` to hold timer modes, remaining time, current phase, and completion counts. `ContentView` owns the shared model and sound player, while `StartView` presents the different pages. That keeps the timer state available as the user moves between screens.

Completed focus sessions and rests are stored with SwiftData. Rest sessions use one shared type, with their duration distinguishing short and long rests. The Stats page reads those records and presents a donut chart with total time in its centre, a bar chart of sessions over time, and a line chart of focus minutes. The period selector filters the data by day, week, month, year, or all time.

For sound, I added MP3 files to the asset catalog and used `AVAudioPlayer` through a `SoundscapePlayer`. A person can choose an ambient track from the Sound menu; playback starts with Play, pauses with the timer, and stops when the timer is reset. A separate medieval fanfare plays once when a focus session completes.

I also added an ActivityKit Live Activity with a WidgetKit extension. Its button starts a timer display for the Lock Screen and Dynamic Island, and Play, Pause, and Reset update or end that display. Static illustrations are stored in the asset catalog and shown above the timers.

## Technical decisions and challenges

One important decision was to keep short and long rests as a single `rest` record in SwiftData. This makes the statistics easier to aggregate while preserving the actual duration of each rest.

Another challenge was combining navigation with a timer that must survive view changes. Keeping the `ViewModel` owned by the app’s root view lets the Start screen present full-screen timer pages without recreating the timer state. The custom tab bar now lives only on Start, and each presented page has an X button that returns there.

The Live Activity introduced a separate WidgetKit target and an ActivityKit attributes type that must be understood by both the app and its extension. The Live Activity can display a countdown while the app is backgrounded, but the app’s own timer logic still uses `Timer`. iOS can suspend that logic, so automatic focus-to-rest transitions and SwiftData saves are not guaranteed while the app remains suspended. This is a clear next technical problem to solve.

## Testing and results

I added unit coverage for timer controls, focus-to-short-rest transitions, the three-focus-to-long-rest cycle, sound selection and playback state, and SwiftData persistence. The UI test was updated to follow the current Start → Focus → Start → Stats navigation.

The project test run completed with **7 tests passed and 0 failed**. Later UI and asset changes also built successfully.

## What I learned and what I want to explore next

This project helped me see how a timer feature reaches across several parts of an iOS app: state management, persistence, audio, charts, navigation, and system surfaces such as the Dynamic Island. It also showed me that displaying a background countdown is different from keeping the app’s business logic running in the background.

Next, I would explore a reliable background completion flow using scheduled local notifications and persisted timer deadlines. I would also like to add a controllable clock for deterministic timer tests, refine accessibility and localisation, and check the illustrations and layouts on a wider range of device sizes.
