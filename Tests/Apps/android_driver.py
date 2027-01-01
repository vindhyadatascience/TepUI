"""Finds things through uiautomator, which reads what TalkBack does, and uses them with taps. For the device in $ANDROID_SERIAL."""
import os, re, shutil, subprocess, time
import xml.etree.ElementTree as ET

PACKAGE = "org.example.small"
ADB = shutil.which("adb") or os.path.join(os.environ["ANDROID_HOME"], "platform-tools", "adb")


def adb(*command, check=True):
    return subprocess.run([ADB, *command], check=check, capture_output=True, timeout=120).stdout


class Driver:
    def __init__(self, program):
        adb("uninstall", PACKAGE, check=False)
        adb("install", program)
        self.start()

    def shell(self, command):
        return adb("shell", command).decode(errors="replace")

    def start(self):
        self.shell(f"monkey --pct-syskeys 0 -p {PACKAGE} -c android.intent.category.LAUNCHER 1")

    def widen(self):
        self.shell("input keyevent HOME")
        time.sleep(2)
        self.shell(f"am force-stop {PACKAGE}; wm size 1600x2400; wm density 320")
        time.sleep(3)
        self.start()

    def close(self):
        self.shell("wm size reset; wm density reset")
        adb("uninstall", PACKAGE, check=False)

    def restart(self):
        # As when the system needs the memory: the app goes to the background first, where it saves what it has to.
        self.shell("input keyevent HOME")
        time.sleep(2)
        self.shell(f"am force-stop {PACKAGE}")
        self.start()

    def elements(self):
        """What shows: node, the nodes around it, name."""
        text = adb("exec-out", "uiautomator", "dump", "/dev/tty", check=False).decode(errors="replace")
        found = []

        def visit(node, around):
            about = node.attrib
            if about.get("package") == PACKAGE:
                for name in {about.get("text"), about.get("content-desc")} - {"", None}:
                    found.append((about, around, name))
            for child in node:
                visit(child, [about] + around)

        try:
            visit(ET.fromstring(text[text.index("<?xml"):text.rindex(">") + 1]), [])
        except (ValueError, ET.ParseError):  # it was moving
            pass
        return found

    def names(self):
        return [name for _, _, name in self.elements()]

    def find(self, name, acts=False):
        """The last one, which is in front. What acts is what takes the tap: the control that is or holds the text."""
        matches = [(node, around) for node, around, text in self.elements() if text == name]
        if not acts:
            return matches[-1][0] if matches else None
        controls = [next((each for each in [node] + around if each.get("clickable") == "true"), None) for node, around in matches]
        controls = [control for control in controls if control is not None and control.get("enabled") == "true"]
        return controls[-1] if controls else None

    def is_on(self, name):
        for node, around, text in self.elements():
            if text == name:
                for each in [node] + around:
                    if each.get("checkable") == "true":
                        return each.get("checked") == "true"

    @staticmethod
    def middle(node):
        left, top, right, bottom = map(int, re.findall(r"-?\d+", node.get("bounds")))
        return (left + right) // 2, (top + bottom) // 2

    def tap(self, name):
        # A slow emulator takes its time to open a menu, and says nothing of the screen while something on it moves.
        end = time.time() + 15
        while not (control := self.find(name, acts=True)):
            if time.time() > end:
                raise LookupError(f"no {name!r} to tap; on screen: {self.names()}")
            time.sleep(0.2)
        self.shell("input tap %d %d" % self.middle(control))
        time.sleep(0.5)

    def hold(self, name):
        x, y = self.middle(self.find(name))
        self.shell(f"input swipe {x} {y} {x} {y} 900")
        time.sleep(0.5)

    def choose(self, picker, option):
        self.tap(picker)
        self.tap(option)

    def type(self, name, text):
        self.tap(name)
        end = time.time() + 5
        while not self.has_keyboard() and time.time() < end:
            time.sleep(0.2)
        # Compose selects at the next frame, for which a slow emulator takes its time.
        time.sleep(0.5)
        self.shell("input keycombination CTRL_LEFT A; sleep 0.5; input keyevent DEL")
        if text:
            self.shell("input text '%s'" % text.replace(" ", "%s"))
        time.sleep(0.3)

    def step(self, name, button):
        """The button beside the text."""
        y = self.middle(self.find(name))[1]
        nodes = [node for node, _, text in self.elements() if text == button]
        self.shell("input tap %d %d" % self.middle(min(nodes, key=lambda node: abs(self.middle(node)[1] - y))))
        time.sleep(0.5)

    def step_up(self, name): self.step(name, "Increment")

    def step_down(self, name): self.step(name, "Decrement")

    def has_keyboard(self): return "mInputShown=true" in self.shell("dumpsys input_method")

    def back(self):
        if self.has_keyboard():  # which it would only close
            self.shell("input keyevent BACK")
            time.sleep(0.5)
        self.shell("input keyevent BACK")
        time.sleep(0.5)

    def picture(self, path):
        with open(path, "wb") as file:
            file.write(adb("exec-out", "screencap", "-p"))
