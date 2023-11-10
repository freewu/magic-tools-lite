<template>
  <div class="clock-container">
    <flip-item :total="2" :current="timeArr[0]"/>
    <flip-item :total="9" :current="timeArr[1]"/>
    <div class="colon"></div>
    <flip-item :total="5" :current="timeArr[2]"/>
    <flip-item :total="9" :current="timeArr[3]"/>
    <div class="colon"></div>
    <flip-item :total="5" :current="timeArr[4]"/>
    <flip-item :total="9" :current="timeArr[5]"/>
  </div>
</template>

<script>
import FlipItem from './flip-item.vue'
import { getTimeArr } from './utils'

export default {
	name: "FlipClock",
	components: {
		FlipItem
	},
	data() {
		return {
			timeArr: getTimeArr()
		}
	},
	mounted() {
		this.startTimer()
	},
	beforeDestroy() {
		this.stopTimer()
	},
	methods: {
		startTimer() {
			this.timer = setTimeout(() => {
				this.stopTimer()
				this.timeArr = getTimeArr()
				this.startTimer()
			}, 1000)
		},
		stopTimer() {
			clearTimeout(this.timer)
		}
	}
}
</script>

<style lang='scss' scoped>
.clock-container {
	display: flex;
}
</style>