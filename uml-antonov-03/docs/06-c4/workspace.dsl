workspace "ИС поликлиники" "Учебная модель" {

    model {
        patient = person "Пациент" "Записывается на приём"
        doctor = person "Врач" "Ведёт приём"
        reg = person "Регистратор" "Помогает записать"
        
        emias = softwareSystem "ЕМИАС" "Региональная шина" "Внешняя"
        lab = softwareSystem "Лаборатория" "Анализы" "Внешняя"

        pc = softwareSystem "ИС поликлиники" {
            web = container "Портал пациента" "Запись, медкарта" "React"
            desktop = container "АРМ Врача" "Ведение приёма" "C#"
            api = container "Backend API" "Бизнес-логика" "Kotlin, Spring Boot" {
                apptController = component "AppointmentController" "REST API" "Spring MVC"
                apptService = component "AppointmentService" "Логика записи" "Kotlin"
                medService = component "MedicalRecordService" "Медкарта" "Kotlin"
                repo = component "JPA Repositories" "Доступ к данным" "Spring Data"
            }
            worker = container "Сервис уведомлений" "Напоминания" "Kotlin"
            db = container "Основная БД" "Данные" "PostgreSQL" "Database"
            bus = container "Очередь событий" "События" "RabbitMQ" "Queue"
        }

        patient -> web "Использует" "HTTPS"
        doctor -> desktop "Использует"
        reg -> web "Использует" "HTTPS"
        web -> api "Вызывает" "JSON/HTTPS"
        desktop -> api "Вызывает" "JSON/HTTPS"
        api -> db "Читает и пишет" "JDBC"
        api -> bus "Публикует события" "AMQP"
        bus -> worker "Доставляет события" "AMQP"
        worker -> emias "Синхронизирует" "HTTPS"
        worker -> lab "Отправляет направления" "HL7"

        web -> apptController "POST /appointments" "JSON/HTTPS"
        desktop -> apptController "POST /appointments" "JSON/HTTPS"
        apptController -> apptService "Вызывает"
        apptService -> medService "Использует"
        apptService -> repo "Использует"
        repo -> db "Читает и пишет" "JDBC"

        views {
            systemContext pc "Context" {
                include *
                autolayout lr
            }
            container pc "Containers" {
                include *
                autolayout lr
            }
            component api "Components" {
                include *
                autolayout lr
            }
            theme default
        }
    }
}