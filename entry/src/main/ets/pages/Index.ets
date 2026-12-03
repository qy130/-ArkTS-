import { Task } from '../model/Task';
import { loadTaskList, saveTaskList } from '../utils/PreferencesUtil';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct Index {
  @State taskList: Task[] = [];
  @State inputText: string = '';
  @State tipMsg: string = '';
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear() {
    // 页面加载读取本地保存的任务
    this.loadData();
  }

  // 加载持久化数据
  async loadData() {
    this.taskList = await loadTaskList(this.context);
  }

  // 保存当前任务列表到本地
  async saveData() {
    await saveTaskList(this.context, this.taskList);
  }

  // 新增待办
  async addTask() {
    this.tipMsg = '';
    // 边界校验：禁止空任务
    if (this.inputText.trim().length === 0) {
      this.tipMsg = '任务内容不能为空！';
      return;
    }
    const newId = Date.now(); // 使用时间戳作为唯一id
    const now = new Date().toLocaleString();
    const newTask = new Task(newId, this.inputText.trim(), false, now);
    this.taskList.push(newTask);
    this.inputText = '';
    await this.saveData();
  }

  // 切换完成状态
  async toggleFinish(task: Task) {
    task.isFinished = !task.isFinished;
    await this.saveData();
  }

  // 删除任务
  async deleteTask(id: number) {
    this.taskList = this.taskList.filter(item => item.id !== id);
    await this.saveData();
  }

  build() {
    Column() {
      Text('待办备忘录')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20, bottom: 16 })

      // 输入区域
      Row() {
        TextInput({ text: this.inputText, placeholder: "请输入待办任务" })
          .layoutWeight(1)
          .onChange((val: string) => {
            this.inputText = val;
          })
        Button('新增')
          .margin({ left: 8 })
          .onClick(() => {
            this.addTask();
          })
      }
      .width('92%')
      .margin({ bottom: 8 })

      // 提示文字（空任务提示）
      if (this.tipMsg.length > 0) {
        Text(this.tipMsg)
          .fontSize(14)
          .fontColor(Color.Red)
          .margin({ bottom: 8 })
      }

      // 任务列表
      if (this.taskList.length === 0) {
        Text('暂无待办任务')
          .fontSize(16)
          .fontColor('#888888')
          .margin({ top:30 })
      } else {
        List() {
          ForEach(this.taskList, (item: Task) => {
            ListItem() {
              Row() {
                Checkbox()
                  .select(item.isFinished)
                  .onChange(() => {
                    this.toggleFinish(item);
                  })
                Text(item.title)
                  .layoutWeight(1)
                  .fontSize(16)
                  .decoration({ type: item.isFinished ? TextDecorationType.LineThrough : TextDecorationType.None })
                  .fontColor(item.isFinished ? '#999999' : Color.Black)
                Button('删除', { type: ButtonType.Normal, stateEffect: true })
                  .fontSize(13)
                  .backgroundColor('#ed4040')
                  .onClick(() => {
                    this.deleteTask(item.id);
                  })
              }
              .width('100%')
              .padding({ top:10, bottom:10, left:6, right:6 })
            }
          }, (item: Task) => item.id.toString())
        }
        .width('92%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left:10, right:10 })
  }
}
