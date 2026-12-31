package com.example.backend.modules.workflows.entity;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.*;
@Entity
@Table(name="system_settings", uniqueConstraints=@UniqueConstraint(columnNames="setting_key"))
public class SystemSetting {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id;
 @Column(name="setting_key", nullable=false, length=140)
 private String settingKey;
 @Column(name="setting_value", columnDefinition="TEXT")
 private String settingValue;
 @Column(name="group_name", length=80)
 private String groupName;
 @Column(name="description", length=255)
 private String description;
 @PrePersist void prePersist(){ if(groupName==null) groupName="General"; }
 public Long getId(){return id;} public void setId(Long v){id=v;}
 public String getSettingKey(){return settingKey;} public void setSettingKey(String v){settingKey=v;}
 public String getSettingValue(){return settingValue;} public void setSettingValue(String v){settingValue=v;}
 public String getGroupName(){return groupName;} public void setGroupName(String v){groupName=v;}
 public String getDescription(){return description;} public void setDescription(String v){description=v;}
}
