import Foundation

enum DemoData {

    // MARK: - Moves

    static let moves: [ParkourMove] = [
        ParkourMove(
            id: "catLeap",
            name: "Cat Leap",
            category: .jump,
            difficulty: .intermediate,
            description: "A controlled jump between two elevated surfaces, landing crouched like a cat to absorb the impact.",
            iconSystemName: "arrow.up.right.circle.fill"
        ),
        ParkourMove(
            id: "precisionJump",
            name: "Precision Jump",
            category: .jump,
            difficulty: .advanced,
            description: "A jump that demands landing exactly on a small or narrow target, such as a rail or ledge corner.",
            iconSystemName: "scope"
        ),
        ParkourMove(
            id: "kongVault",
            name: "Kong Vault",
            category: .vault,
            difficulty: .intermediate,
            description: "A diving vault over an obstacle, hands planted first with the body passing between the arms.",
            iconSystemName: "figure.jumprope"
        ),
        ParkourMove(
            id: "dashVault",
            name: "Dash Vault",
            category: .vault,
            difficulty: .beginner,
            description: "A fast, low vault where one hand touches the obstacle for balance while the legs swing through together.",
            iconSystemName: "bolt.fill"
        ),
        ParkourMove(
            id: "underbar",
            name: "Underbar",
            category: .vault,
            difficulty: .intermediate,
            description: "Diving feet-first through a gap beneath a rail or barrier, gripping it briefly to pull the body through.",
            iconSystemName: "arrow.down.right.circle.fill"
        ),
        ParkourMove(
            id: "wallRun",
            name: "Wall Run",
            category: .climb,
            difficulty: .advanced,
            description: "Running up a vertical surface to reach a ledge just out of jumping range.",
            iconSystemName: "figure.climbing"
        ),
        ParkourMove(
            id: "parkourRoll",
            name: "Parkour Roll",
            category: .roll,
            difficulty: .beginner,
            description: "A diagonal shoulder roll that dissipates landing impact after a jump or vault.",
            iconSystemName: "arrow.triangle.2.circlepath"
        ),
        ParkourMove(
            id: "railBalance",
            name: "Rail Balance",
            category: .balance,
            difficulty: .intermediate,
            description: "Walking or running along a narrow rail or ledge while maintaining balance and control.",
            iconSystemName: "figure.stand"
        ),
    ]

    static func move(id: String) -> ParkourMove? {
        moves.first { $0.id == id }
    }

    // MARK: - Tutorials

    static let tutorials: [Tutorial] = [
        Tutorial(
            id: "catLeap-tutorial",
            moveId: "catLeap",
            title: "Your First Cat Leap",
            summary: "Build the confidence to jump between two surfaces and land soft.",
            steps: [
                "Start with a gap you could comfortably step over, not jump.",
                "Push off with both legs and reach for the far edge with your hands.",
                "Land with bent arms and legs, chest towards the surface, like a cat.",
                "Gradually increase the gap once landings feel controlled.",
            ],
            isPremium: false
        ),
        Tutorial(
            id: "precisionJump-tutorial",
            moveId: "precisionJump",
            title: "Sticking the Precision Jump",
            summary: "Land exactly where you aim, every time.",
            steps: [
                "Pick a clear, obvious target — a corner or marked spot works best.",
                "Swing your arms back then forward explosively as you jump.",
                "Keep your eyes on the landing spot the entire time, not your feet.",
                "Land on the balls of your feet and freeze — stick it before moving on.",
            ],
            isPremium: true
        ),
        Tutorial(
            id: "kongVault-tutorial",
            moveId: "kongVault",
            title: "Clearing Obstacles with a Kong Vault",
            summary: "The classic diving vault for clearing waist-height obstacles at speed.",
            steps: [
                "Approach at a controlled jog — speed comes later, not first.",
                "Dive forward and plant both hands flat on the obstacle.",
                "Pull your knees up and through between your arms.",
                "Push off with your hands as your legs clear, landing ready to run.",
            ],
            isPremium: false
        ),
        Tutorial(
            id: "dashVault-tutorial",
            moveId: "dashVault",
            title: "Fast and Low: The Dash Vault",
            summary: "A quick one-hand vault for maintaining speed through a route.",
            steps: [
                "Approach the obstacle at a jog, leading with your weaker foot.",
                "Plant one hand on the surface as your legs swing through together.",
                "Keep your hips high to clear the obstacle without snagging.",
                "Land running — this vault is about keeping momentum, not stopping.",
            ],
            isPremium: false
        ),
        Tutorial(
            id: "underbar-tutorial",
            moveId: "underbar",
            title: "Threading the Underbar",
            summary: "Dive feet-first through a gap beneath a rail with control.",
            steps: [
                "Approach the gap and judge whether you're diving or stepping through.",
                "Grip the bar or rail with both hands as your body passes beneath.",
                "Tuck your knees to clear the gap cleanly.",
                "Release the grip only once your body is safely through.",
            ],
            isPremium: true
        ),
        Tutorial(
            id: "wallRun-tutorial",
            moveId: "wallRun",
            title: "Running Up Walls",
            summary: "Reach ledges that are just out of jumping range.",
            steps: [
                "Sprint directly at the wall — hesitation kills momentum.",
                "Plant your lead foot flat against the wall at hip height.",
                "Drive upward off that foot, reaching for the ledge with both hands.",
                "Pull yourself up and over as soon as you have a grip.",
            ],
            isPremium: true
        ),
        Tutorial(
            id: "parkourRoll-tutorial",
            moveId: "parkourRoll",
            title: "Rolling Out Safely",
            summary: "Turn hard landings into smooth, safe transitions.",
            steps: [
                "Land with bent knees and let your momentum carry you forward.",
                "Tuck your chin and roll diagonally across your back, shoulder to hip.",
                "Keep your limbs tucked in — never roll straight down your spine.",
                "Practice from standing before adding it after jumps.",
            ],
            isPremium: false
        ),
        Tutorial(
            id: "railBalance-tutorial",
            moveId: "railBalance",
            title: "Finding Your Balance on Rails",
            summary: "Walk and run along narrow surfaces with confidence.",
            steps: [
                "Start on a wide, low rail before progressing to narrower ones.",
                "Keep your eyes fixed ahead, not down at your feet.",
                "Use small, quick steps rather than long strides.",
                "Hold your arms out slightly for balance adjustments.",
            ],
            isPremium: true
        ),
    ]

    static func tutorial(forMoveId moveId: String) -> Tutorial? {
        tutorials.first { $0.moveId == moveId }
    }

    // MARK: - Demo users

    static let alex = ParkourUser(
        id: "alex",
        name: "Alex",
        age: 19,
        gender: "Female",
        joinDate: Date()
    )

    static let jordan = ParkourUser(
        id: "jordan",
        name: "Jordan",
        age: 27,
        gender: "Male",
        joinDate: daysAgo(182)
    )

    static let allUsers: [ParkourUser] = [alex, jordan]

    // MARK: - Seed data per user

    static let alexSessions: [TrainingSession] = []
    static let alexGoals: [MoveGoal] = []

    static let jordanSessions: [TrainingSession] = {
        let moveIds = ["catLeap", "kongVault", "dashVault", "precisionJump", "parkourRoll", "wallRun", "railBalance", "underbar"]
        return (0..<15).map { index in
            let moveId = moveIds[index % moveIds.count]
            let attempts = 8 + (index % 5)
            let successes = max(1, attempts - (4 - (index % 4)))
            return TrainingSession(
                id: "jordan-session-\(index)",
                date: daysAgo(180 - index * 11),
                moveId: moveId,
                attempts: attempts,
                successes: successes,
                notes: "Felt good today, working on consistency."
            )
        }
    }()

    static let jordanGoals: [MoveGoal] = [
        MoveGoal(
            id: "jordan-goal-1",
            moveId: "precisionJump",
            goalKind: "Hit a 10-rep streak",
            targetValue: 10,
            currentValue: 6,
            setAt: daysAgo(20),
            achievedAt: nil
        ),
        MoveGoal(
            id: "jordan-goal-2",
            moveId: "wallRun",
            goalKind: "Land it cleanly",
            targetValue: 1,
            currentValue: 0,
            setAt: daysAgo(9),
            achievedAt: nil
        ),
        MoveGoal(
            id: "jordan-goal-3",
            moveId: "dashVault",
            goalKind: "Hit a 10-rep streak",
            targetValue: 10,
            currentValue: 10,
            setAt: daysAgo(60),
            achievedAt: daysAgo(35)
        ),
    ]

    // MARK: - Helpers

    static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
    }
}
