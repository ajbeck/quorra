import ClientVPN
import DatabaseProxy
import Foundation
import IAMIdentityCenter
import Testing
@testable import QuorraAppLogic

@Suite("Menu bar content")
struct MenuBarContentTests {
    private let now = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: .now)!
    private let defaultID = DefaultIMDSEndpoint.stableIDString

    private func snapshot(_ configure: (inout MenuBarSnapshot) -> Void) -> MenuBarSnapshot {
        var snapshot = MenuBarSnapshot()
        configure(&snapshot)
        return snapshot
    }

    private func items(_ configure: (inout MenuBarSnapshot) -> Void) -> [MenuBarItem] {
        MenuBarContent.groups(for: snapshot(configure), now: now).flatMap(\.self)
    }

    private func submenu(_ id: String, activity: [String] = [], _ configure: (inout MenuBarSnapshot) -> Void) -> [MenuBarSection] {
        MenuBarContent.submenu(forItem: id, in: snapshot(configure), activity: activity)
    }

    private func titles(_ sections: [MenuBarSection]) -> [[String]] { sections.map { $0.rows.map(\.title) } }

    private func row(_ title: String, in sections: [MenuBarSection]) -> MenuBarRow? {
        sections.flatMap(\.rows).first { $0.title == title }
    }

    private func defaultEndpoint(_ profile: String = "acme:prod:admin", _ state: IMDSEndpointState = .inactive, needs session: String? = nil, canRepair: Bool = false) -> MenuBarSnapshot.Endpoint {
        .init(id: defaultID, name: DefaultIMDSEndpoint.name, profileName: profile, bindAddress: DefaultIMDSEndpoint.bindAddress, port: 80, state: state, sessionNeedingSignIn: session, canRepair: canRepair)
    }

    private func endpoint(_ profile: String = "acme:dev", _ state: IMDSEndpointState = .inactive, id: String = "build", needs session: String? = nil) -> MenuBarSnapshot.Endpoint {
        .init(id: id, name: "build-agent", profileName: profile, bindAddress: "127.0.0.1", port: 7201, state: state, sessionNeedingSignIn: session)
    }

    // MARK: - Whole menu

    @Test func emptyStoreShowsOnlyAppItems() {
        #expect(MenuBarContent.groups(for: MenuBarSnapshot()).isEmpty)
        #expect(titles(MenuBarContent.appSections) == [["Settings…", "Open Quorra"], ["Quit Quorra"]])
        #expect(MenuBarContent.appSections.flatMap(\.rows).map(\.shortcut) == [",", "o", "q"])
    }

    @Test func everythingIsListedOnceWithFavouritesFirst() {
        let snapshot = snapshot {
            $0.endpoints = [endpoint(), defaultEndpoint()]
            $0.sessions = [.init(name: "acme", status: .signedOut)]
            $0.vpns = [.init(id: "a", name: "lab", status: .disconnected), .init(id: "b", name: "office", isFavorite: true, status: .disconnected)]
            $0.databases = [.init(id: "a", name: "logs", localPort: 1), .init(id: "b", name: "orders", isFavorite: true, localPort: 2)]
        }
        let groups = MenuBarContent.groups(for: snapshot, now: now)
        #expect(groups.map { $0.map(\.title) } == [["acme:prod:admin"], ["acme"], ["build-agent"], ["office", "lab", "orders", "logs"]])
        let ids = groups.flatMap(\.self).map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func everyItemHasASubmenuThatStartsWithItsControl() throws {
        let snapshot = snapshot {
            $0.profileChoices = ["acme:dev"]
            $0.endpoints = [defaultEndpoint("acme:dev", .active(port: 7114)), endpoint("acme:dev", .failed(port: 7201, message: "Busy."))]
            $0.sessions = [.init(name: "acme", status: .signedOut)]
            $0.vpns = [.init(id: "a", name: "office", status: .connected)]
            $0.databases = [.init(id: "a", name: "orders", localPort: 5432)]
        }
        for item in MenuBarContent.groups(for: snapshot, now: now).flatMap(\.self) {
            let first = try #require(MenuBarContent.submenu(forItem: item.id, in: snapshot).first?.rows.first, "\(item.title) has no submenu")
            #expect(first.action == item.control?.action, "\(item.title) starts with something else")
        }
        #expect(MenuBarContent.submenu(forItem: "missing", in: snapshot).isEmpty)
    }

    @Test func veryLongProfileNamesKeepTheirRole() {
        let real = "astrocompute:ilttu-self-hosted:accountadmin"
        #expect(MenuBarRow(real).displayTitle == real)
        let long = MenuBarRow("session:" + String(repeating: "a", count: 80) + ":accountadmin").displayTitle
        #expect(long.count == 60 && long.hasPrefix("session:") && long.hasSuffix(":accountadmin"))
    }

    @Test func messageReplacesTheSubtitleUntilTheItemIsWorkingAgain() {
        let id = MenuBarContent.databaseItemID("a")
        func item(isWorking: Bool) -> MenuBarItem? {
            items {
                $0.databases = [.init(id: "a", name: "orders", localPort: 5432, isWorking: isWorking)]
                $0.messages = [id: "Database sign-in succeeded."]
            }.first
        }
        #expect(item(isWorking: false)?.subtitle == "Database sign-in succeeded.")
        #expect(item(isWorking: true)?.subtitle == "Starting…")
    }

    @Test func reasonTooLongForItsRowIsWrittenOutInTheSubmenu() {
        let reason = "Quorra could not reach the database server through the office VPN. Check that the server name is right."
        let sections = submenu("database.a") { $0.databases = [.init(id: "a", name: "orders", localPort: 1, status: .init(state: .failed, issue: reason))] }
        let lines = sections[0].rows
        #expect(lines.count > 1 && lines.allSatisfy { $0.title.count <= 48 && $0.action == nil })
        #expect(lines.map(\.title).joined(separator: " ") == reason)
        #expect(sections[1].rows.first?.title == "Retry")
        let short = submenu("database.a") { $0.databases = [.init(id: "a", name: "orders", localPort: 1, status: .init(state: .failed, issue: "No answer."))] }
        #expect(short[0].rows.first?.title == "Retry")
        // A long subtitle that isn't a problem, such as a long profile name, isn't repeated.
        let healthy = submenu(MenuBarContent.endpointItemID("build")) { $0.endpoints = [endpoint("astrocompute:ilttu-self-hosted:accountadmin")] }
        #expect(healthy[0].rows.map(\.title) == ["Turn On"])
    }

    /// Standard items open their submenus on hover, so nothing beside the rows may be one with a submenu.
    @Test func onlyItemsThatOpenOnAClickHaveSubmenus() {
        #expect(MenuBarContent.appSections.flatMap(\.rows).allSatisfy { $0.submenu.isEmpty })
        #expect(MenuBarContent.newItem.control == nil)
    }

    @Test func newItemsWaitForWhatTheyBelongTo() {
        func actions(_ configure: (inout MenuBarSnapshot) -> Void) -> [MenuBarAction?] {
            submenu(MenuBarContent.newItem.id, configure).flatMap(\.rows).map(\.action)
        }
        #expect(actions { _ in } == [.new(.session), nil, nil, .new(.database), .new(.databaseCredential), .importVPN, .importDatabase])
        let ready = actions { $0.sessions = [.init(name: "acme", status: .signedOut)]; $0.profileChoices = ["acme:dev"] }
        #expect(ready.allSatisfy { $0 != nil })
    }

    @Test func itemsInUseCannotBeEditedOrDeleted() {
        let configure: (inout MenuBarSnapshot) -> Void = {
            $0.vpns = [.init(id: "v", name: "office", status: .connected), .init(id: "w", name: "lab", status: .blocked)]
            $0.databases = [.init(id: "a", name: "orders", localPort: 1, vpnID: "v", status: .init(state: .listening)), .init(id: "b", name: "logs", localPort: 2)]
        }
        #expect(row("Delete…", in: submenu("vpn.v", configure))?.action == nil)
        #expect(row("Delete…", in: submenu("vpn.w", configure))?.action == .delete(.vpn("w")))
        #expect(row("Edit…", in: submenu("database.a", configure))?.action == nil)
        #expect(row("Edit…", in: submenu("database.b", configure))?.action == .edit(.database("b")))
        // The default endpoint's address is fixed and it is always there.
        #expect(row("Edit…", in: submenu(MenuBarContent.endpointItemID(defaultID)) { $0.endpoints = [defaultEndpoint()] }) == nil)
    }

    // MARK: - Endpoints

    @Test func defaultEndpointIsNamedByItsProfileAndSaysWhatItIsDoing() {
        func item(_ state: IMDSEndpointState) -> MenuBarItem? { items { $0.endpoints = [defaultEndpoint("p", state)] }.first }
        #expect(item(.inactive)?.title == "p")
        #expect(item(.inactive)?.subtitle == "Off. Apps on this Mac get no AWS credentials")
        #expect(item(.inactive)?.control == .toggle(isOn: false, .startEndpoint(defaultID)))
        #expect(item(.starting(port: 7114))?.status == .working)
        #expect(item(.starting(port: 7114))?.control == .toggle(isOn: true, .stopEndpoint(defaultID)))
        #expect(item(.active(port: 7114))?.subtitle == "Available to every app on this Mac")
        #expect(item(.active(port: 7114))?.control == .toggle(isOn: true, .stopEndpoint(defaultID)))
        #expect(item(.failed(port: 7114, message: "Port 7114 is in use."))?.subtitle == "Port 7114 is in use.")
        #expect(item(.failed(port: 7114, message: "Port 7114 is in use."))?.control == .button("Retry", .startEndpoint(defaultID)))
    }

    @Test func endpointWithoutAProfileCannotTurnOn() {
        let withProfiles = items { $0.endpoints = [defaultEndpoint(""), endpoint("")]; $0.profileChoices = ["p"] }
        #expect(withProfiles.map(\.title) == ["No Profile", "build-agent"])
        #expect(withProfiles.map(\.control) == [.toggle(isOn: false, nil), .toggle(isOn: false, nil)])
        let firstRun = items { $0.endpoints = [defaultEndpoint("")] }
        #expect(firstRun.map(\.control) == [.button("Set Up", .openQuorra)])
    }

    @Test func endpointNamesItsProfileOnlyWhenTheNamesDiffer() {
        var same = endpoint("build-agent")
        #expect(items { $0.endpoints = [same] }.first?.subtitle == "Endpoint off")
        #expect(items { $0.endpoints = [endpoint()] }.first?.subtitle == "Endpoint off, serves acme:dev")
        #expect(items { $0.endpoints = [endpoint("acme:dev", .active(port: 7202))] }.first?.subtitle == "Endpoint on, port 7202, serves acme:dev")
        same.state = .active(port: 7201)
        #expect(items { $0.endpoints = [same] }.first?.subtitle == "Endpoint on, port 7201")
    }

    @Test func endpointThatNeedsSignInOffersIt() {
        let running = items { $0.endpoints = [defaultEndpoint("p", .active(port: 7114), needs: "acme")] }.first
        #expect(running?.status == .attention)
        #expect(running?.control == .button("Sign In", .signIn("acme")))
        // Starting it again signs in first.
        let failed = items { $0.endpoints = [endpoint("p", .failed(port: 7201, message: "No token."), needs: "acme")] }.first
        #expect(failed?.subtitle == "Sign in to acme to turn this on")
        #expect(failed?.control == .button("Sign In", .startEndpoint("build")))
        // One that is off still turns on with its switch.
        let off = items { $0.endpoints = [endpoint("p", needs: "acme")] }.first
        #expect(off?.control == .toggle(isOn: false, .startEndpoint("build")))
    }

    @Test func endpointWaitingForSignInCanBeTurnedOff() {
        let item = items {
            $0.endpoints = [endpoint("p", needs: "acme")]
            $0.waitingForSignIn = [MenuBarContent.endpointItemID("build"): "acme"]
        }.first
        #expect(item?.status == .working)
        #expect(item?.subtitle == "Waiting for you to sign in to acme")
        #expect(item?.control == .toggle(isOn: true, .stopEndpoint("build")))
    }

    @Test func brokenRoutingOffersRepairAndTurningOff() {
        let endpoints = [defaultEndpoint("p", .failed(port: 80, message: "The extension could not connect."), canRepair: true)]
        #expect(items { $0.endpoints = endpoints }.first?.control == .button("Repair", .repairDefaultEndpoint))
        #expect(items { $0.endpoints = endpoints }.first?.subtitle == "macOS isn't sending requests to Quorra")
        let first = submenu(MenuBarContent.endpointItemID(defaultID)) { $0.endpoints = endpoints }.first
        #expect(first?.rows.map(\.action) == [.repairDefaultEndpoint, .stopEndpoint(defaultID)])
    }

    @Test func defaultEndpointSubmenuSwitchesProfilesAndCopiesCredentials() throws {
        let sections = submenu(MenuBarContent.endpointItemID(defaultID), activity: ["02:24:10  /latest/api/token  200"]) {
            $0.endpoints = [defaultEndpoint("acme:prod:admin", .active(port: 7114))]
            $0.profileChoices = ["acme:dev", "acme:prod:admin"]
        }
        #expect(titles(sections) == [["Turn Off"], ["Copy Credentials", "Copy Address", "Restart", "Recent Requests"], ["acme:dev", "acme:prod:admin"], ["Show in Quorra"]])
        #expect(sections[2].title == "Use on This Mac")
        #expect(sections[2].rows.map(\.isChecked) == [false, true])
        #expect(sections[2].rows.map(\.action) == [.serveProfile("acme:dev", endpoint: defaultID), .serveProfile("acme:prod:admin", endpoint: defaultID)])
        // The proxy's own port isn't part of the address tools use.
        #expect(row("Copy Address", in: sections)?.action == .copy("http://169.254.169.254:80"))
        #expect(row("Copy Credentials", in: sections)?.action == .copyCredentials(.environment(.bash), profile: "acme:prod:admin"))
        #expect(row("Recent Requests", in: sections)?.submenu.flatMap(\.rows).map(\.title) == ["02:24:10  /latest/api/token  200"])

        let profile = sections[2].rows[0].submenu
        #expect(titles(profile) == [
            ["Copy Credentials", "Copy for fish", "Copy for PowerShell"], ["Copy Access Key", "Copy Secret Key", "Copy Session Token"],
            ["Renew Credentials"], ["Edit…", "Delete…", "Show in Quorra"],
        ])
        #expect(profile[1].rows.map(\.action) == [.copyCredentials(.accessKey, profile: "acme:dev"), .copyCredentials(.secretKey, profile: "acme:dev"), .copyCredentials(.sessionToken, profile: "acme:dev")])
    }

    @Test func otherEndpointSubmenuPicksAProfileWithoutNestingFurther() {
        let sections = submenu(MenuBarContent.endpointItemID("build")) { $0.endpoints = [endpoint()]; $0.profileChoices = ["acme:dev"] }
        #expect(titles(sections) == [["Turn On"], ["Copy Address", "Restart", "Recent Requests"], ["acme:dev"], ["Edit…", "Delete…", "Show in Quorra"]])
        #expect(sections[2].title == "Serve")
        #expect(sections[2].rows.allSatisfy { $0.submenu.isEmpty })
        #expect(row("Copy Address", in: sections)?.action == .copy("http://127.0.0.1:7201"))
        #expect(row("Restart", in: sections)?.action == nil)
        #expect(row("Recent Requests", in: sections)?.submenu.isEmpty == true)
    }

    // MARK: - Sessions

    @Test func signedInSessionHasNoControlSoItCannotBeSignedOutByAccident() {
        let later = now.addingTimeInterval(3600), nextDay = now.addingTimeInterval(86_400)
        let sessions: [MenuBarSnapshot.Session] = [
            .init(name: "acme", status: .signedIn(expiresAt: later, canRefresh: true)),
            .init(name: "beta", status: .signedIn(expiresAt: nextDay, canRefresh: false)),
        ]
        let items = items { $0.sessions = sessions }
        #expect(items.map(\.subtitle) == [
            "Signed in until \(later.formatted(date: .omitted, time: .shortened))",
            "Signed in until \(nextDay.formatted(date: .abbreviated, time: .shortened))",
        ])
        #expect(items.allSatisfy { $0.control == nil })
        #expect(titles(submenu("session.acme") { $0.sessions = sessions }) == [["Refresh", "Sign In Again…", "Sign Out"], ["Edit…", "Delete…", "Show in Quorra"]])
        #expect(titles(submenu("session.beta") { $0.sessions = sessions }) == [["Sign In Again…", "Sign Out"], ["Edit…", "Delete…", "Show in Quorra"]])
    }

    @Test func signingInCanBeCancelledAndReopened() {
        let sessions: [MenuBarSnapshot.Session] = [.init(name: "acme", status: .signingIn), .init(name: "beta", status: .signingIn, userCode: "ABCD-EFGH")]
        #expect(items { $0.sessions = sessions }.map(\.control) == [.button("Cancel", .cancelSignIn("acme")), .button("Cancel", .cancelSignIn("beta"))])
        #expect(titles(submenu("session.acme") { $0.sessions = sessions }).first == ["Open Browser Again", "Cancel Sign-In"])
        let withCode = submenu("session.beta") { $0.sessions = sessions }
        #expect(row("Copy Code ABCD-EFGH", in: withCode)?.action == .copy("ABCD-EFGH"))
    }

    @Test func endedSessionsOfferSignInAndRenewableOnesDoNotNeedIt() {
        let items = items {
            $0.sessions = [
                .init(name: "acme", status: .signedOut), .init(name: "beta", status: .expired(expiredAt: now, canRefresh: false)),
                .init(name: "gamma", status: .expired(expiredAt: now, canRefresh: true)),
            ]
        }
        #expect(items.map(\.subtitle) == ["Signed out", "Sign-in expired", "Expired, renews when used"])
        #expect(items.map(\.control) == [.button("Sign In", .signIn("acme")), .button("Sign In", .signIn("beta")), nil])
    }

    // MARK: - VPNs

    @Test func vpnSwitchConnectsCancelsAndDisconnects() {
        func item(_ status: ClientVPNStatus) -> MenuBarItem? { items { $0.vpns = [.init(id: "a", name: "office", status: status)] }.first }
        #expect(item(.disconnected)?.subtitle == "VPN off")
        #expect(item(.disconnected)?.control == .toggle(isOn: false, .connectVPN("a")))
        #expect(item(.connecting)?.control == .toggle(isOn: true, .disconnectVPN))
        #expect(item(.signingIn)?.subtitle == "Finish signing in with your browser")
        #expect(item(.connected)?.subtitle == "VPN connected")
        #expect(item(.connected)?.control == .toggle(isOn: true, .disconnectVPN))
        #expect(item(.disconnecting)?.control == .toggle(isOn: false, nil))
        func firstTitle(_ status: ClientVPNStatus) -> String? { submenu("vpn.a") { $0.vpns = [.init(id: "a", name: "office", status: status)] }.first?.rows.first?.title }
        #expect([.disconnected, .connecting, .connected].map(firstTitle) == ["Connect", "Cancel", "Disconnect"])
    }

    @Test func failedVPNShowsWhyAndOffersAFreshSignIn() {
        for status in [ClientVPNStatus.failed(.timedOut), .dropped(.timedOut)] {
            let vpns = [MenuBarSnapshot.VPN(id: "a", name: "office", status: status, hasSavedSignIn: true)]
            let item = items { $0.vpns = vpns }.first
            #expect(item?.subtitle == ClientVPNLiveFailure.timedOut.localizedDescription)
            #expect(item?.status == .attention)
            #expect(item?.control == .button("Retry", .connectVPN("a")))
            #expect(titles(submenu("vpn.a") { $0.vpns = vpns }).suffix(3) == [["Retry"], ["Sign In Again…"], ["Edit…", "Delete…", "Show in Quorra"]])
        }
    }

    @Test func otherVPNsWaitForTheConnectedOne() {
        let vpns: [MenuBarSnapshot.VPN] = [.init(id: "a", name: "office", status: .connected), .init(id: "b", name: "lab", status: .blocked, hasSavedSignIn: true)]
        let lab = items { $0.vpns = vpns }.last
        #expect(lab?.subtitle == "Disconnect office first")
        #expect(lab?.control == .toggle(isOn: false, nil))
        #expect(row("Sign In Again…", in: submenu("vpn.b") { $0.vpns = vpns }) == nil)
        let office = submenu("vpn.a") { $0.vpns = vpns; $0.vpnAddress = "10.0.4.17" }
        #expect(row("Copy IP Address", in: office)?.action == .copy("10.0.4.17"))
    }

    // MARK: - Databases

    @Test func databaseSwitchStartsAndStops() {
        func item(_ status: ProxyEndpointStatus) -> MenuBarItem? { items { $0.databases = [.init(id: "a", name: "orders", localPort: 15432, status: status)] }.first }
        #expect(item(.init())?.subtitle == "Database off")
        #expect(item(.init())?.control == .toggle(isOn: false, .startDatabase("a")))
        #expect(item(.init(state: .checkingUpstream))?.control == .toggle(isOn: true, .stopDatabase("a")))
        #expect(item(.init(state: .listening))?.subtitle == "Database on localhost:15432")
        #expect(item(.init(state: .listening, activeConnections: 1))?.subtitle == "Database on localhost:15432, 1 client")
        #expect(item(.init(state: .listening, activeConnections: 2))?.subtitle == "Database on localhost:15432, 2 clients")
        #expect(item(.init(state: .failed, issue: "The host didn't answer."))?.subtitle == "The host didn't answer.")
        #expect(item(.init(state: .failed))?.control == .button("Retry", .startDatabase("a")))
    }

    @Test func databaseSaysWhenItsVPNComesFirst() {
        func item(_ vpn: ClientVPNStatus, isWorking: Bool, isTesting: Bool = false) -> MenuBarItem? {
            items {
                $0.vpns = [.init(id: "v", name: "office", status: vpn)]
                $0.databases = [.init(id: "a", name: "orders", localPort: 5432, vpnID: "v", isWorking: isWorking, isTesting: isTesting)]
            }.last
        }
        #expect(item(.connecting, isWorking: true)?.subtitle == "Connecting office first")
        #expect(item(.connected, isWorking: true)?.subtitle == "Starting…")
        #expect(item(.connected, isWorking: true)?.control == .toggle(isOn: true, nil))
        #expect(item(.connected, isWorking: true, isTesting: true)?.subtitle == "Testing…")
        #expect(item(.connected, isWorking: true, isTesting: true)?.control == .toggle(isOn: false, nil))
    }

    @Test func databaseWhoseVPNIsBlockedSaysSo() {
        let configure: (inout MenuBarSnapshot) -> Void = {
            $0.vpns = [.init(id: "v1", name: "office", status: .connected), .init(id: "v2", name: "lab", status: .blocked)]
            $0.databases = [.init(id: "a", name: "orders", localPort: 5432, vpnID: "v2")]
        }
        #expect(items(configure).last?.subtitle == "Disconnect office first")
        #expect(items(configure).last?.control == .toggle(isOn: false, nil))
        #expect(row("Test Connection", in: submenu("database.a", configure))?.action == nil)
    }

    @Test func databaseSubmenuCopiesWhatAClientNeeds() {
        let sections = submenu("database.a", activity: ["02:21:07  Client connected"]) {
            $0.databases = [.init(id: "a", name: "orders", localPort: 15432, localURL: "postgresql://quorra@127.0.0.1:15432/orders", clientCommand: "psql", hasLocalPassword: true)]
        }
        #expect(titles(sections) == [["Turn On"], ["Copy URL", "Copy Password", "Copy Command", "Test Connection", "Recent Activity"], ["Edit…", "Delete…", "Show in Quorra"]])
        #expect(row("Copy Password", in: sections)?.action == .copyDatabasePassword("a"))
        #expect(row("Test Connection", in: sections)?.action == .testDatabase("a"))

        let running = submenu("database.a") { $0.databases = [.init(id: "a", name: "orders", localPort: 15432, status: .init(state: .listening))] }
        #expect(titles(running) == [["Turn Off"], ["Test Connection", "Recent Activity"], ["Edit…", "Delete…", "Show in Quorra"]])
        #expect(row("Test Connection", in: running)?.action == nil)
    }

    @Test func clientCommandPromptsOnlyWhenThereIsAPassword() {
        var draft = DatabaseConnectionDraft(localPort: 15432, database: "orders")
        #expect(draft.clientCommand == "psql \"host=127.0.0.1 port=15432 dbname=orders user=quorra sslmode=disable\" -W")
        draft.localAuthentication = .trustLoopback
        draft.engine = .mysql
        #expect(draft.clientCommand == "mysql --host=127.0.0.1 --port=15432 --user=quorra --ssl-mode=DISABLED orders")
    }
}
