/**
一、元旦：1月1日放假，与周末连休。
二、春节：2月10日至17日放假调休，共8天。2月4日（星期日）、2月18日（星期日）上班。鼓励各单位结合带薪年休假等制度落实，安排职工在除夕（2月9日）休息。
三、清明节：4月4日至6日放假调休，共3天。4月7日（星期日）上班。
四、劳动节：5月1日至5日放假调休，共5天。4月28日（星期日）、5月11日（星期六）上班。
五、端午节：6月10日放假，与周末连休。
六、中秋节：9月15日至17日放假调休，共3天。9月14日（星期六）上班。
七、国庆节：10月1日至7日放假调休，共7天。9月29日（星期日）、10月12日（星期六）上班。
 */
export const dataList = [
	{ 
		"name": "元旦",
		"start_date": new Date("2023-12-30"),
		"end_date": new Date("2024-01-01"),
		"exchange_date": [],
	},
	{
		"name": "春节",
		"start_date": new Date("2024-02-10"),
		"end_date": new Date("2024-02-17"),
		"exchange_date": [new Date("2024-02-04"),new Date("2024-02-18")],
	},
	{
		"name": "清明节",
		"start_date": new Date("2024-04-04"),
		"end_date": new Date("2024-04-06"),
		"exchange_date": [new Date("2024-04-07")],
	},
	{
		"name": "劳动节",
		"start_date": new Date("2024-05-01"),
		"end_date": new Date("2024-05-05"),
		"exchange_date": [new Date("2024-04-28"), new Date("2024-05-11")],
	},
	{
		"name": "端午节",
		"start_date": new Date("2024-06-08"),
		"end_date": new Date("2024-06-10"),
		"exchange_date": [],
	},
	{
		"name": "中秋节",
		"start_date": new Date("2024-09-15"),
		"end_date": new Date("2024-09-17"),
		"exchange_date": [new Date("2024-09-14")],
	},
	{
		"name": "国庆节",
		"start_date": new Date("2024-10-01"),
		"end_date": new Date("2024-10-07"),
		"exchange_date": [new Date("2024-09-29"),new Date("2024-10-12")],
	}
]