#!/usr/bin/env python3
"""生成 iPhone 快捷指令「Binsen」的各语言版本（shortcuts/ 里那些 .shortcut 的源码）。

    python3 scripts/shortcuts.py [输出目录] [语言 ...]      默认输出到 build/shortcuts，生成全部语言

每种语言输出到 <输出目录>/<语言>/Binsen.plist。签名要在 Mac 上做，一条命令：
    zsh scripts/sign-shortcuts.sh en ja es zh-Hant

文件名必须一直叫 Binsen.shortcut：导入后捷径的名字就是文件名，所以各语言放在不同文件夹里，而不是改文件名。
简体中文版在 shortcuts/Binsen.shortcut（老链接不变），其他语言在 shortcuts/<语言>/Binsen.shortcut。
加一种语言：在 STRINGS 里照着加一组，再到 README 里链过去。
"""
import os
import plistlib
import sys
import uuid

LIST = "Binsen"
# 列表标识用占位值：快捷指令找不到这个标识时会按名字「Binsen」找列表（实测），所以谁导入都能用
LIST_ID = "<x-apple-reminderkit://REMCDList/00000000-0000-4000-8000-000000000000>"
ROUNDS, WAIT = 15, 2          # 回执最多等 15 轮 × 2 秒：iCloud 一来一回一般 5–20 秒

# 用户在 iPhone 上看得到的全部文字。if_result / reminders 是编辑捷径时变量胶囊上显示的名字，只影响显示，
# 快捷指令靠 OutputUUID 找变量。menu_voice / menu_text 同时用作菜单项和对应分支的标题，两处必须一致。
STRINGS = {
    "zh-Hans": dict(menu_prompt="录音还是打字？", menu_voice="录音", menu_text="文本",
                    ask_prompt="要贴到 Mac 的文字", empty="没有内容，这次没发出",
                    delivered="已贴到 Mac ✓", asleep="Mac 可能在睡眠，醒来后会自动补上",
                    if_result="如果的结果", reminders="提醒事项"),
    "zh-Hant": dict(menu_prompt="錄音還是打字？", menu_voice="錄音", menu_text="文字",
                    ask_prompt="要貼到 Mac 的文字", empty="沒有內容，這次沒有送出",
                    delivered="已貼到 Mac ✓", asleep="Mac 可能在睡眠，醒來後會自動補上",
                    if_result="如果的結果", reminders="提醒事項"),
    "en": dict(menu_prompt="Voice or text?", menu_voice="Voice", menu_text="Text",
               ask_prompt="Text to paste on your Mac", empty="Nothing to send.",
               delivered="Pasted on your Mac ✓", asleep="Your Mac may be asleep. It'll paste as soon as it wakes up.",
               if_result="If Result", reminders="Reminders"),
    "ja": dict(menu_prompt="音声とテキスト、どちらにしますか？", menu_voice="音声", menu_text="テキスト",
               ask_prompt="Mac に貼るテキスト", empty="内容がないので、送信しませんでした",
               delivered="Mac に貼りました ✓", asleep="Mac がスリープ中かもしれません。起きたら自動で貼ります",
               if_result="If の結果", reminders="リマインダー"),
    "es": dict(menu_prompt="¿Voz o texto?", menu_voice="Voz", menu_text="Texto",
               ask_prompt="Texto para pegar en el Mac", empty="No hay texto; no se ha enviado nada.",
               delivered="Pegado en el Mac ✓", asleep="Puede que el Mac esté dormido. Se pegará en cuanto despierte.",
               if_result="Resultado de Si", reminders="Recordatorios"),
}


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


def receipt(t):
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
          WFCondition=101, WFInput=variable(output(found, t["reminders"]))),     # 101 = 没有任何值
        notify(t["delivered"]),
        A("is.workflow.actions.exit"),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=2),
        A("is.workflow.actions.repeat.count", GroupingIdentifier=loop, WFControlFlowMode=2),
        notify(t["asleep"]),
    ]


def binsen(t):
    """分享表单传来的文字直接发；直接运行时先选「录音」或「文本」→ 提醒事项「Binsen」→ 等回执"""
    got, choice, passed, merged, check = U(), U(), U(), U(), U()
    menu = lambda mode, **kw: A("is.workflow.actions.choosefrommenu", GroupingIdentifier=choice,
                                WFControlFlowMode=mode, **kw)
    return [
        A("is.workflow.actions.conditional", GroupingIdentifier=got, WFControlFlowMode=0,
          WFCondition=100, WFInput=variable({"Type": "ExtensionInput"})),            # 100 = 有任何值
        A("is.workflow.actions.gettext", UUID=passed, WFTextActionText=text({"Type": "ExtensionInput"})),
        A("is.workflow.actions.conditional", GroupingIdentifier=got, WFControlFlowMode=1),
        menu(0, WFMenuPrompt=t["menu_prompt"], WFMenuItems=[t["menu_voice"], t["menu_text"]]),
        menu(1, WFMenuItemTitle=t["menu_voice"]),
        A("is.workflow.actions.dictatetext", UUID=U(), WFDictateTextStopListening="On Tap"),   # 说完点一下结束
        menu(1, WFMenuItemTitle=t["menu_text"]),
        A("is.workflow.actions.ask", UUID=U(), WFInputType="Text", WFAllowsMultilineText=True,
          WFAskActionPrompt=t["ask_prompt"]),
        menu(2),
        A("is.workflow.actions.conditional", GroupingIdentifier=got, WFControlFlowMode=2, UUID=merged),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=0,
          WFCondition=101, WFInput=variable(output(merged, t["if_result"]))),
        notify(t["empty"]),
        A("is.workflow.actions.exit"),
        A("is.workflow.actions.conditional", GroupingIdentifier=check, WFControlFlowMode=2),
        add_reminder(output(merged, t["if_result"])),
    ] + receipt(t)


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
    langs = sys.argv[2:] or list(STRINGS)
    for lang in langs:
        if lang not in STRINGS:
            sys.exit(f"没有这种语言：{lang}（可选：{' '.join(STRINGS)}）")
        os.makedirs(os.path.join(out, lang), exist_ok=True)
        with open(os.path.join(out, lang, "Binsen.plist"), "wb") as f:
            plistlib.dump(workflow(binsen(STRINGS[lang]), share_sheet=True), f, fmt=plistlib.FMT_XML)
        print("✓", lang)


if __name__ == "__main__":
    main()
