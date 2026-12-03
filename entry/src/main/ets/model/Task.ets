export class Task {
  id: number;
  title: string;
  isFinished: boolean;
  createTime: string;

  constructor(id: number, title: string, isFinished: boolean, createTime: string) {
    this.id = id;
    this.title = title;
    this.isFinished = isFinished;
    this.createTime = createTime;
  }
}
