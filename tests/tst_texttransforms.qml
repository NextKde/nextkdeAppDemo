pragma ComponentBehavior: Bound

import QtQuick
import QtTest
import "../shared/qml/foundation" as Foundation

Item {
    id: fixture
    property int released: 0

    Component {
        id: itemFactory
        Item {
            id: item
            property alias stretch: stretch
            property alias turn: turn
            property bool observeParent: false
            property var evaluations: ({ count: 0 })
            readonly property bool transformed: {
                ++evaluations.count
                const target = observeParent ? parent : item
                return target !== null && Foundation.AppTheme.hasActiveTransform(target)
            }
            transform: [
                Translate { x: 4 },
                Scale { id: stretch },
                Rotation { id: turn }
            ]
        }
    }

    Component {
        id: completedFactory
        Item {
            id: target
            property bool replace: false
            property Scale stretch: Scale {}
            property Rotation turn: Rotation { angle: 15 }
            readonly property bool transformed: Foundation.AppTheme.hasActiveTransform(target)
            transform: Translate { x: 4 }
            Component.onCompleted: {
                if (replace)
                    transform = [turn]
                else
                    transform.push(stretch)
            }
        }
    }

    Component {
        id: hostFactory
        Item {
            property Scale stretch: Scale { xScale: 1.3 }
            property Rotation turn: Rotation { angle: 8 }
        }
    }

    Component {
        id: disposable
        Item {
            transform: Scale {}
            Component.onDestruction: ++fixture.released
        }
    }

    Component {
        id: delegateFactory
        Item {
            readonly property bool transformed: Foundation.AppTheme.hasActiveTransform(this)
        }
    }

    TestCase {
        name: "TextTransformLifetime"
        when: windowShown

        function init() {
            failOnWarning(/depends on non-|Binding loop|TypeError|ReferenceError|Unable to assign|Cannot assign/)
        }

        function settle() {
            let done = false
            Qt.callLater(function() {
                Qt.callLater(function() { done = true })
            })
            tryVerify(() => done)
        }

        function test_explicit_transforms() {
            const item = createTemporaryObject(itemFactory, fixture)
            verify(item)
            settle()
            verify(!item.transformed)
            item.stretch.xScale = 0.9
            verify(item.transformed)
            item.turn.angle = 10
            item.stretch.xScale = 1
            verify(item.transformed)
            item.turn.angle = 0
            verify(!item.transformed)
            item.stretch.yScale = 1.1
            verify(item.transformed)
            item.stretch.yScale = 1
            verify(!item.transformed)
        }

        function test_transforms_installed_during_completion() {
            const appended = createTemporaryObject(completedFactory, fixture)
            verify(appended)
            settle()
            verify(!appended.transformed)
            appended.stretch.xScale = 1.1
            verify(appended.transformed)
            appended.stretch.xScale = 1
            verify(!appended.transformed)

            // Check equal-length replacement in its own event turn.
            const replaced = createTemporaryObject(completedFactory, fixture, { replace: true })
            verify(replaced)
            settle()
            verify(replaced.transformed)
            replaced.turn.angle = 0
            verify(!replaced.transformed)
        }

        function test_list_restored_after_second_binding() {
            const host = createTemporaryObject(completedFactory, fixture)
            verify(host)
            settle()

            host.transform = [host.stretch]
            const first = createTemporaryObject(itemFactory, host, { observeParent: true })
            verify(first && !first.transformed)
            host.transform = [host.turn]
            const second = createTemporaryObject(itemFactory, host, { observeParent: true })
            verify(second)
            host.transform = [host.stretch]
            settle()

            verify(!first.transformed && !second.transformed)
            const before = second.evaluations.count
            host.turn.angle = 30
            compare(second.evaluations.count, before)
            host.stretch.yScale = 1.1
            verify(first.transformed && second.transformed)
        }

        function test_setup_queued_before_binding_data() {
            return [
                { tag: "same-turn", nested: false, shared: false },
                { tag: "next-turn", nested: true, shared: false },
                { tag: "same-turn-siblings", nested: false, shared: true },
                { tag: "next-turn-siblings", nested: true, shared: true }
            ]
        }

        function test_setup_queued_before_binding(row) {
            const host = createTemporaryObject(hostFactory, fixture)
            let child = null
            function bindChild() {
                Qt.callLater(function() { host.transform = [host.stretch] })
                child = createTemporaryObject(itemFactory, host, { observeParent: true })
            }
            // Queue bindChild ahead of the first check in the nested case.
            // A sibling reuses the host's pending snapshot before that check runs.
            if (row.nested)
                Qt.callLater(bindChild)
            const first = row.shared
                ? createTemporaryObject(itemFactory, host, { observeParent: true })
                : createTemporaryObject(delegateFactory, fixture)
            verify(first && !first.transformed)
            if (!row.nested)
                bindChild()
            settle()
            settle()
            verify(child && child.transformed)
            compare(first.transformed, row.shared)
            host.stretch.xScale = 1
            verify(!child.transformed)
            verify(!first.transformed)
        }

        function test_transform_notification_after_list_edit() {
            const host = createTemporaryObject(hostFactory, fixture)
            host.transform = [host.stretch, host.turn]
            const child = createTemporaryObject(itemFactory, host, { observeParent: true })
            settle()
            verify(child.transformed)
            host.transform = [host.turn]
            host.turn.angle = 0
            settle()
            verify(!child.transformed)

            const other = createTemporaryObject(hostFactory, fixture)
            other.transform = [other.stretch]
            const reader = createTemporaryObject(itemFactory, other, { observeParent: true })
            settle()
            verify(reader.transformed)
            other.transform = []
            other.stretch.yScale = 1.1
            settle()
            verify(!reader.transformed)
        }

        function test_unrelated_items_do_not_invalidate_a_live_binding() {
            const item = createTemporaryObject(itemFactory, fixture)
            verify(item)
            settle()
            const before = item.evaluations.count
            // Keep more than the former cache limit alive together. Clearing
            // and repopulating the table used to invalidate even idle bindings.
            for (let i = 0; i < 513; ++i)
                verify(createTemporaryObject(delegateFactory, fixture))
            settle()
            compare(item.evaluations.count, before)
            item.stretch.xScale = 1.1
            verify(item.transformed)
            item.stretch.xScale = 1
            verify(!item.transformed)
        }

        function test_reparent_and_rename() {
            const first = createTemporaryObject(itemFactory, fixture)
            const second = createTemporaryObject(itemFactory, fixture)
            verify(first && second)
            const child = createTemporaryObject(itemFactory, first, { observeParent: true })
            verify(child)
            settle()
            first.stretch.xScale = 1.1
            verify(child.transformed)
            child.parent = second
            verify(!child.transformed)
            const before = child.evaluations.count
            first.stretch.xScale = 1
            compare(child.evaluations.count, before)
            second.objectName = "renamed"
            second.turn.angle = 15
            verify(child.transformed)
            second.turn.angle = 0
            verify(!child.transformed)
        }

        function inspectWithoutParent() {
            const item = disposable.createObject(null)
            verify(item)
            verify(!Foundation.AppTheme.hasActiveTransform(item))
        }

        function test_inspection_does_not_retain_the_item() {
            const before = fixture.released
            inspectWithoutParent()
            settle()
            gc()
            tryCompare(fixture, "released", before + 1)
        }
    }
}
