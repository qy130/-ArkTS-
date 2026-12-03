import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { Task } from '../model/Task';

const STORE_NAME = 'task_store';
const KEY_TASK_LIST = 'task_list';

async function getPreferences(context: common.UIAbilityContext): Promise<preferences.Preferences> {
  return await preferences.getPreferences(context, STORE_NAME);
}

export async function saveTaskList(context: common.UIAbilityContext, taskList: Task[]): Promise<void> {
  const pref = await getPreferences(context);
  await pref.put(KEY_TASK_LIST, JSON.stringify(taskList));
  await pref.flush();
}

export async function loadTaskList(context: common.UIAbilityContext): Promise<Task[]> {
  try {
    const pref = await getPreferences(context);
    const jsonStr = await pref.get(KEY_TASK_LIST, '[]') as string;
    const rawArr = JSON.parse(jsonStr) as Array<Task>;
    return rawArr.map(item => new Task(item.id, item.title, item.isFinished, item.createTime));
  } catch (err) {
    return [];
  }
}
