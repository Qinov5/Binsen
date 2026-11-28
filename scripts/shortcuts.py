#!/usr/bin/env python3
"""生成 iPhone 快捷指令「Binsen」和「Binsen 拍照」（就是 shortcuts/ 里那两个文件的源码）。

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
    """分享表单传来的文字，或直接运行时弹出的输入框 → 提醒事项「Binsen」→ 等回执"""
    return [add_reminder({"Type": "ExtensionInput"})] + receipt()


def binsen_photo():
    """拍照 → 识别文字 → 确认或修改 → 提醒事项「Binsen」→ 等回执"""
    photo, found, check, asked = U(), U(), U(), U()
    return [
        A("is.workflow.actions.takephoto", UUID=photo),
        A("is.workflow.actions.extracttextfromimage", UUID=found),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=0,
          WFCondition=101, WFInput=variable(output(found, "图像中的文本"))),
        notify("没有认出文字，换个角度再拍一次"),
        A("is.workflow.actions.exit"),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=2),
        A("is.workflow.actions.ask", UUID=asked, WFInputType="Text", WFAllowsMultilineText=True,
          WFAskActionPrompt="贴到 Mac 前可以改一改", WFAskActionDefaultAnswer=text(output(found, "图像中的文本"))),
        add_reminder(output(asked, "提供的输入")),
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
    for name, wf in [("Binsen", workflow(binsen(), share_sheet=True, ask_when_empty=True)),
                     ("Binsen 拍照", workflow(binsen_photo()))]:
        with open(os.path.join(out, name + ".plist"), "wb") as f:
            plistlib.dump(wf, f, fmt=plistlib.FMT_XML)
        print("✓", name)


if __name__ == "__main__":
    main()
