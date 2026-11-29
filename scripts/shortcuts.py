#!/usr/bin/env python3
"""生成 iPhone 快捷指令「Binsen」（就是 shortcuts/Binsen.shortcut 的源码）。

在 Mac 上重新生成并签名：
    python3 scripts/shortcuts.py build/shortcuts && mkdir -p build/unsigned
    for f in build/shortcuts/*.plist; do n=$(basename "$f" .plist)
      plutil -convert binary1 -o "build/unsigned/$n.shortcut" "$f"
      shortcuts sign --mode anyone --input "build/unsigned/$n.shortcut" --output "shortcuts/$n.shortcut"
    done
导入后捷径的名字就是文件名。
"""
import os
import plistlib
import sys
import uuid

LIST = "Binsen"
# 列表标识用占位值：快捷指令找不到这个标识时会按名字「Binsen」找列表（实测），所以谁导入都能用
LIST_ID = "<x-apple-reminderkit://REMCDList/00000000-0000-4000-8000-000000000000>"
ROUNDS, WAIT = 15, 2          # 回执最多等 15 轮 × 2 秒：iCloud 一来一回一般 5–20 秒


def U():
    return str(uuid.uuid4()).upper()


def A(ident, **params):
    return {"WFWorkflowActionIdentifier": ident, "WFWorkflowActionParameters": params}


def output(uid, name):
    """引用某个动作的输出"""
    return {"OutputName": name, "OutputUUID": uid, "Type": "ActionOutput"}


def text(*parts):
    """由文字和变量拼成的文本参数"""
    s, attachments = "", {}
    for p in parts:
        if isinstance(p, str):
            s += p
        else:
            attachments["{%d, 1}" % (len(s.encode("utf-16-le")) // 2)] = p
            s += "￼"
    return {"Value": {"string": s, "attachmentsByRange": attachments}, "WFSerializationType": "WFTextTokenString"}


def variable(att):
    return {"Type": "Variable", "Variable": {"Value": att, "WFSerializationType": "WFTextTokenAttachment"}}


def notify(body):
    return A("is.workflow.actions.notification", UUID=U(), WFNotificationActionBody=body)


def add_reminder(title):
    return A("is.workflow.actions.addnewreminder", UUID=U(),
             WFCalendarDescriptor={"Identifier": LIST_ID, "IsAllCalendar": False, "Title": LIST},
             WFCalendarItemCalendar=LIST, WFCalendarItemTitle=text(title))


def receipt():
    """送达回执：Mac 贴好后会把提醒事项标成已完成，所以列表里没有未完成的就说明已经贴上了"""
    loop, check, found = U(), U(), U()
    rows = [{"Enumeration": LIST, "Operator": 4, "Property": "List", "Removable": True, "VariableOverrides": {}},
            {"Bool": False, "Operator": 4, "Property": "Is Completed", "Removable": True, "VariableOverrides": {}}]
    return [
        A("is.workflow.actions.repeat.count", GroupingIdentifier=loop, WFControlFlowMode=0, WFRepeatCount=ROUNDS),
        A("is.workflow.actions.delay", WFDelayTime=WAIT),
        A("is.workflow.actions.nothing"),     # 不让上一步的输出流进「查找提醒事项」
        A("is.workflow.actions.filter.reminders", UUID=found, WFContentItemLimitEnabled=False,
          WFContentItemFilter={"Value": {"WFActionParameterFilterPrefix": 1, "WFActionParameterFilterTemplates": rows,
                                         "WFContentPredicateBoundedDate": False},
                               "WFSerializationType": "WFContentPredicateTableTemplate"}),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=0,
          WFCondition=101, WFInput=variable(output(found, "提醒事项"))),     # 101 = 没有任何值
        notify("已贴到 Mac ✓"),
        A("is.workflow.actions.exit"),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=2),
        A("is.workflow.actions.repeat.count", GroupingIdentifier=loop, WFControlFlowMode=2),
        notify("Mac 可能在睡眠，醒来后会自动补上"),
    ]


def binsen():
    """分享表单传来的文字直接发；直接运行时先选「录音」或「文本」→ 提醒事项「Binsen」→ 等回执"""
    got, choice, passed, merged, check = U(), U(), U(), U(), U()
    menu = lambda mode, **kw: A("is.workflow.actions.choosefrommenu", GroupingIdentifier=choice,
                                WFControlFlowMode=mode, **kw)
    return [
        A("is.workflow.actions.conditional", GroupingIdentifier=got, WFControlFlowMode=0,
          WFCondition=100, WFInput=variable({"Type": "ExtensionInput"})),            # 100 = 有任何值
        A("is.workflow.actions.gettext", UUID=passed, WFTextActionText=text({"Type": "ExtensionInput"})),
        A("is.workflow.actions.conditional", GroupingIdentifier=got, WFControlFlowMode=1),
        menu(0, WFMenuPrompt="录音还是打字？", WFMenuItems=["录音", "文本"]),
        menu(1, WFMenuItemTitle="录音"),
        A("is.workflow.actions.dictatetext", UUID=U(), WFDictateTextStopListening="On Tap"),   # 说完点一下结束
        menu(1, WFMenuItemTitle="文本"),
        A("is.workflow.actions.ask", UUID=U(), WFInputType="Text", WFAllowsMultilineText=True,
          WFAskActionPrompt="要贴到 Mac 的文字"),
        menu(2),
        A("is.workflow.actions.conditional", GroupingIdentifier=got, WFControlFlowMode=2, UUID=merged),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=0,
          WFCondition=101, WFInput=variable(output(merged, "如果的结果"))),
        notify("没有内容，这次没发出"),
        A("is.workflow.actions.exit"),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=2),
        add_reminder(output(merged, "如果的结果")),
    ] + receipt()


TEXT_INPUTS = ["WFStringContentItem", "WFRichTextContentItem", "WFURLContentItem",
               "WFSafariWebPageContentItem", "WFArticleContentItem"]


def workflow(actions, share_sheet=False, ask_when_empty=False):
    wf = {
        "WFQuickActionSurfaces": [],
        "WFWorkflowActions": actions,
        "WFWorkflowClientVersion": "5206.0.5",
        "WFWorkflowHasOutputFallback": False,
        "WFWorkflowHasShortcutInputVariables": share_sheet,
        "WFWorkflowIcon": {"WFWorkflowIconGlyphNumber": 61465, "WFWorkflowIconStartColor": 4274264319},
        "WFWorkflowImportQuestions": [],
        "WFWorkflowInputContentItemClasses": TEXT_INPUTS if share_sheet else ["WFStringContentItem"],
        "WFWorkflowMinimumClientVersion": 900,
        "WFWorkflowMinimumClientVersionString": "900",
        "WFWorkflowOutputContentItemClasses": [],
        "WFWorkflowTypes": (["ActionExtension"] if share_sheet else []) + ["WFWorkflowTypeShowInSearch"],
    }
    if ask_when_empty:        # 直接运行（操作按钮、主屏幕、Siri）时弹出输入框
        wf["WFWorkflowNoInputBehavior"] = {"Name": "WFWorkflowNoInputBehaviorAskForInput",
                                           "Parameters": {"ItemClass": "WFStringContentItem"}}
    return wf


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "build/shortcuts"
    os.makedirs(out, exist_ok=True)
    for name, wf in [("Binsen", workflow(binsen(), share_sheet=True))]:
        with open(os.path.join(out, name + ".plist"), "wb") as f:
            plistlib.dump(wf, f, fmt=plistlib.FMT_XML)
        print("✓", name)


if __name__ == "__main__":
    main()
