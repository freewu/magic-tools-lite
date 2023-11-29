<template>
	<view class="content">
		<view class="day dis">
			<text>{{year}}年{{month}}月</text>
			<view class="dis">
				<view @click="lastMonth">上个月</view>
				<view  @click="nextMonth">下个月</view>
			</view>
		</view>
		<view class="table">
			<view class="t-header dis">
				<view class="hthander" v-for="(item,index) of evrday" :key="index">
					{{item}}
				</view>
			</view>
			<view class="tr">
				<view class="td" v-for="(item,index) of calendarArr" :key="index" @click="selectedDate(item,index)">
					<view v-if="item.isMonth==='yes'">
						<image v-if="isSelect&&item.status == 0" :src="selcetDay.includes(`${item.year}-${item.month}-${item.toDay}`) ? 'http://niushuo.vip/XN/profile/upload/2023/11/14/no-select_20231114140642A129.png':'http://niushuo.vip/XN/profile/upload/2023/11/14/select_20231114140741A131.png'" mode=""></image>
						<view>
							<view>{{item.toDay}}</view>
							<u-icon color="#52C228" name="checkbox-mark" v-if="item.status == 2"></u-icon>
							<view class="text" style="color:#52C228" v-if="[1,0].includes(item.status)">{{item.status == 1 ? '生产中': '待生产' }}</view>
							<view class="text" v-if="[3,4].includes(item.status)">{{item.status == 3 ? '停奶':'异常'}}</view>
						</view>
					</view>
					<view v-else >
						<view style="opacity: 0.3;">
							<view>{{item.toDay}}</view>
						<!-- 	<u-icon color="#52C228" name="checkbox-mark" v-if="index%2==0">
							</u-icon> -->
							<view class="text"></view>
						</view>
					</view>
				</view>
			</view>
		</view>
	</view>
</template>

<script>
	export default {
		name: "calendar",
		data() {
			return {
				evrday: ['日', '一', '二', '三', '四', '五', '六'],
				tody: '', //当前时间
				year: '', //当前年
				month: '', //当前月
				day: '', //当前日
				toTime:'',//当前时间的字符串格式2023-7-17格式
				calendarArr:[],
				selcetDay:[],//停奶选中的天数
			};
		},
		props:{
			theSameMonth:{
				type:Array,
				default: []
			},
			isSelect:{
				type:Boolean,
				default: false
			}
		},
		onLoad() {
			
		},
		mounted() {
			
			this.initDate()
		},
		methods: {
			selectedDate(item,index){ //停奶选中日期
				if(!this.isSelect){ //如果不可以选奶在话不让选奶
					return
				}
				if(this.selcetDay.indexOf(`${item.year}-${item.month}-${item.toDay}`)>=0){
					this.selcetDay.splice(this.selcetDay.indexOf(`${item.year}-${item.month}-${item.toDay}`),1)
				}else{
					//如果停奶选中时间大于七天或者在在生成中状态 return
					if(this.selcetDay.length >= 7) return
					this.selcetDay.push(`${item.year}-${item.month}-${item.toDay}`)
				}
				this.$emit('selectedDate',this.selcetDay)
			},
			initDate() {
				this.tody = new Date();
				this.year = this.tody.getFullYear();
				this.month = this.tody.getMonth() + 1;
				this.day =this.tody.getDate();
				this.toTime = `${this.year}-${this.month}-${this.day}`;
				
				
				this.showday()//做当前月的日期
			},
			getMonthDaty(y,m){//当月多少天
				return (new Date(y,m,0).getDate())
			},
			 getWeek(y,m){//当月一号周几
				 return (new Date(y,m,1).getDay())
			 },
			 isDay(j){//是否当天
				 if(j==this.day&&this.month==(this.tody.getMonth() + 1)){
					  return true
				 }else return  false
				
			 },
			  getDayToTime(val){//2023-7-17格式转化成毫秒值
				  return  new Date(val).getTime();
			  },
			showday(){
				let calendarArr = []
				//当前月
				 for(var j=1;j<=this.getMonthDaty(this.year,this.month);j++){
				 	calendarArr.push({
				 		year:this.year,
				 		month:this.month,
				 		toDay:j,
						isMonth:'yes',
						isDay:this.isDay(j),//是否当前天
						status:''
				 	})
				 }
				 //上一个月
				for(let i = 1;i<=42-this.getMonthDaty(this.year,this.month)-this.getWeek(this.year,this.month-1);i++){
						calendarArr.push({
							year:this.year,
							month:this.month+1,
							toDay:i,
							isMonth:'last',
							isDay:false,
							status:''
						})
		          }
				//下一个月
				for(var j=0;j<this.getWeek(this.year,this.month-1);j++){
					calendarArr.unshift({
						year:this.year,
						month:this.month-1,
						toDay:this.getMonthDaty(this.year,this.month) - j,
						isMonth:'next',
						isDay:false,
						//计算当前月的下个月的状态值
						status:""
					})
				}
				
				
				this.calendarArr = calendarArr.map(item=>{
					for(var i=0;i<this.theSameMonth.length;i++){
						if(item.isMonth =='yes' && `${item.year}-${item.month}-${item.toDay}` == this.theSameMonth[i].riqi){
							return {
								...item,
								status:this.theSameMonth[i].status
							}
						}
					}
					return item
				})
				console.log(this.calendarArr);
			},
		
			getTime(idx){
				return this.toTime.split('-')[idx]*1
			},
			lastMonth(){
				this.calendarArr = [];
				if(this.month>1){
					this.month -=1;
				}else{
					this.month=12;
					this.year -=1;
				}
				//如果是当前月那么当前天当前天如果不是当前天就是第一天
				if(this.month == this.getTime(1)){
					this.day = this.getTime(2)
				}else{
					this.day = 1
				}
				this.showday()//做当前月的日期
			},
			nextMonth(){
				this.calendarArr = []
				if(this.month<12){
					this.month +=1;
				}else{
					this.month=1;
					this.year +=1;
				}
				//如果是当前月那么当前天当前天如果不是当前天就是第一天
				if(this.month == this.getTime(1)){
					this.day = this.getTime(2)
				}else{
					this.day = 1
				}
				this.showday()//做当前月的日期
			},
		},
		
	}
</script>

<style lang="scss" scoped>
	.content {
		background: #fff;
		.dis {
			display: flex;
			justify-content: space-between;
			align-items: center;
		}
		
		.day {
			padding: 20rpx 32rpx;
			text{
				font-weight: 600;
				font-size: 30rpx;
			}
			>view {
				view {
					font-size: 29rpx;
					padding: 3rpx 20rpx;
					text-align: center;
					border: 1px solid #ddd;
				}
			}
		}

		.table {

			padding: 0rpx 24rpx;
			.t-header{
				background: #F2F2F2;
				.hthander {
					font-size: 24rpx;
					font-weight: 400;
					color: #666666;
					padding: 24rpx 20rpx;
					width: 106rpx;
					text-align: center;
				}
			}
			.tr{
				display: flex;
				align-items: center;
				flex-wrap: wrap;
				justify-content: space-between;
				background-color: #fff;
				.td{
					height: 120rpx;
					border:1px solid #F2F2F2;
					padding: 16rpx 10rpx;
					position: relative;
					width: 100rpx;
					box-sizing: border-box;
					display: flex;
					justify-content: center;
					align-items: center;
					flex-direction: column;
					image {
						width: 34rpx;
						height: 34rpx;
						position: absolute;
						right: 3rpx;
						top: 3rpx;
					}
					
					>view {
						
						display: flex;
						justify-content: center;
						align-items: center;
						flex-direction: column;
						font-size: 29rpx;
						font-family: PingFangSC-Medium, PingFang SC;
						font-weight: 600;
						color: #333333;
						margin: auto;
						text-align: center;
						.text {
							font-size: 22rpx;
							font-family: PingFangSC-Regular, PingFang SC;
							font-weight: 400;
							color: #FF4B00;
						}
						.green{
							font-size: 22rpx;
							font-family: PingFangSC-Regular, PingFang SC;
							font-weight: 400;
							color: #52C228;
						}
					}
				}
			}
		}
	}
</style>