import XCTest
@testable import HikkoshiTecho

final class TaskGeneratorTests: XCTestCase {
    func test_single_noVehicle_noPet_excludesVehicleAndPet() {
        let profile = makeProfile(
            household: .single,
            hasVehicle: false,
            hasBike: false,
            hasPet: false,
            petType: nil,
            sameMunicipality: false
        )

        let tasks = TaskGenerator.generate(for: profile)

        XCTAssertTrue(tasks.contains(where: { $0.category == .vehicle }) == false)
        XCTAssertTrue(tasks.contains(where: { $0.category == .pet }) == false)
    }

    func test_family_vehicle_dog_includesAllAndDogTask() {
        let profile = makeProfile(
            household: .family,
            hasVehicle: true,
            hasBike: true,
            hasPet: true,
            petType: .dog,
            sameMunicipality: false
        )

        let tasks = TaskGenerator.generate(for: profile)
        XCTAssertTrue(tasks.contains(where: { $0.category == .vehicle }))
        XCTAssertTrue(tasks.contains(where: { $0.category == .pet }))
        XCTAssertTrue(tasks.contains(where: { $0.id == "pet_dog_registration" }))
    }

    func test_family_cat_excludesDogRegistrationButIncludesPetTask() {
        let profile = makeProfile(
            household: .family,
            hasVehicle: false,
            hasBike: false,
            hasPet: true,
            petType: .cat,
            sameMunicipality: false
        )

        let tasks = TaskGenerator.generate(for: profile)
        XCTAssertFalse(tasks.contains(where: { $0.id == "pet_dog_registration" }))
        XCTAssertTrue(tasks.contains(where: { $0.id == "pet_clinic" }))
    }

    func test_sameMunicipality_excludesTenshutsu_includesTenkyo() {
        let profile = makeProfile(
            household: .single,
            hasVehicle: false,
            hasBike: false,
            hasPet: false,
            petType: nil,
            sameMunicipality: true
        )

        let tasks = TaskGenerator.generate(for: profile)
        XCTAssertFalse(tasks.contains(where: { $0.id == "admin_tenshutsu" }))
        XCTAssertTrue(tasks.contains(where: { $0.id == "admin_tenkyo" }))
    }

    func test_recalculateDueDates_updatesAllAbsoluteDueDates() {
        let profile = makeProfile(
            household: .single,
            hasVehicle: false,
            hasBike: false,
            hasPet: false,
            petType: nil,
            sameMunicipality: false
        )
        let tasks = TaskGenerator.generate(for: profile)
        let newDate = profile.moveDate.adding(days: 10)

        TaskGenerator.recalculateDueDates(tasks: tasks, newMoveDate: newDate)

        XCTAssertTrue(tasks.allSatisfy { task in
            task.absoluteDueDate == newDate.adding(days: task.dueOffsetDays)
        })
    }

    private func makeProfile(
        household: UserProfile.HouseholdType,
        hasVehicle: Bool,
        hasBike: Bool,
        hasPet: Bool,
        petType: UserProfile.PetType?,
        sameMunicipality: Bool
    ) -> UserProfile {
        UserProfile(
            moveDate: Date(timeIntervalSince1970: 1_720_000_000),
            householdType: household,
            hasVehicle: hasVehicle,
            hasBike: hasBike,
            hasPet: hasPet,
            petType: petType,
            fromPrefecture: "東京都",
            toPrefecture: "東京都",
            isSameMunicipality: sameMunicipality,
            notificationEnabled: false
        )
    }
}

