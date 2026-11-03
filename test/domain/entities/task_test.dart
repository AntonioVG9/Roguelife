import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/task.dart';

void main () {
  group('Task',()
  {
    test('se crea correctamente con los valores proporcionados', ()
    {
      final task = Task(
          id: '1' ,
          title:'Estudiar flutter' ,
          description: 'Repasar widgets básicos',
          createdAt: DateTime(2026,1,1));

      expect(task.title, 'Estudiar flutter');
      expect(task.description, 'Repasar widgets básicos');
      expect(task.isCompleted, false);

    });
  });

}